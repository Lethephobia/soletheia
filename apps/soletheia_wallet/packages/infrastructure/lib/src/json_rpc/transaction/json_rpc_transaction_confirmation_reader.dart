import 'dart:async';

import 'package:application/transaction.dart';

import '../json_rpc_client.dart';
import '../json_rpc_subscription_event.dart';
import '../json_rpc_web_socket_client.dart';
import 'get_signature_statuses.dart';
import 'json_rpc_transaction_confirmation_reader_config.dart';
import 'signature_subscription.dart';

class JsonRpcTransactionConfirmationReader
    implements TransactionConfirmationReader {
  const JsonRpcTransactionConfirmationReader({
    required this.client,
    required this.webSocketClient,
    this.config = const JsonRpcTransactionConfirmationReaderConfig(),
  });

  final JsonRpcClient client;
  final JsonRpcWebSocketClient webSocketClient;
  final JsonRpcTransactionConfirmationReaderConfig config;

  @override
  Future<TransactionConfirmation?> fetchBySignature(
    TransactionSignature signature,
  ) {
    return _fetch(signature);
  }

  Future<TransactionConfirmation?> _fetch(
    TransactionSignature signature, {
    bool Function()? isCancelled,
  }) async {
    try {
      final response = await client.call(
        GetSignatureStatuses(signature),
        isCancelled: isCancelled,
      );
      return response.result;
    } on Exception catch (error) {
      throw TransactionConfirmationReadFailed(error);
    }
  }

  @override
  Stream<TransactionConfirmation?> watchBySignature(
    TransactionSignature signature,
  ) {
    final events = webSocketClient.subscribe({
      for (final status in const [
        TransactionConfirmationStatus.confirmed,
        TransactionConfirmationStatus.finalized,
      ])
        status: SignatureSubscription(signature, commitment: status),
    });
    late final StreamController<TransactionConfirmation?> controller;
    Timer? fallback;
    TransactionConfirmation? previous;
    var hasPrevious = false;
    var reading = false;
    var pending = false;

    void publish(TransactionConfirmation? value) {
      if (!controller.hasListener || controller.isClosed) return;
      // A delayed snapshot may predate the latest signature notification.
      if ((value?.confirmationStatus?.index ?? -1) <
          (previous?.confirmationStatus?.index ?? -1)) {
        return;
      }
      if (hasPrevious && value == previous) return;
      previous = value;
      hasPrevious = true;
      controller.add(value);
      if (value?.confirmationStatus ==
          TransactionConfirmationStatus.finalized) {
        unawaited(controller.close());
      }
    }

    Future<void> refresh() async {
      if (reading) {
        pending = true;
        return;
      }
      reading = true;
      do {
        pending = false;
        try {
          publish(
            await _fetch(
              signature,
              isCancelled: () => !controller.hasListener || controller.isClosed,
            ),
          );
        } on TransactionConfirmationReaderException catch (error, stack) {
          if (!controller.hasListener || controller.isClosed) return;
          hasPrevious = false;
          controller.addError(error, stack);
        }
      } while (pending && controller.hasListener && !controller.isClosed);
      reading = false;
    }

    void startFallback() {
      if (fallback != null || controller.isClosed) return;
      unawaited(refresh());
      fallback = Timer.periodic(config.refreshInterval, (_) => refresh());
    }

    controller = StreamController(
      onListen: () {
        final connecting = Timer(config.refreshInterval, startFallback);
        final subscription = events.listen(
          (event) {
            switch (event) {
              case JsonRpcSubscriptionsReady():
                connecting.cancel();
                fallback?.cancel();
                fallback = null;
                // Catch up once after subscribing, including on reconnect.
                unawaited(refresh());
              case JsonRpcNotification(:final key, :final result):
                publish(
                  TransactionConfirmation(
                    slot: previous?.slot,
                    confirmationStatus: key,
                    err: result,
                  ),
                );
            }
          },
          onError: (Object error, StackTrace stack) => startFallback(),
          onDone: startFallback,
        );
        controller.onCancel = () {
          connecting.cancel();
          fallback?.cancel();
          return subscription.cancel();
        };
      },
    );
    return controller.stream;
  }
}
