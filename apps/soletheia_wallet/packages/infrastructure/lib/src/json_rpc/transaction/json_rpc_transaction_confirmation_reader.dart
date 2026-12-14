import 'dart:async';

import 'package:application/transaction.dart';

import '../json_rpc_client.dart';
import '../json_rpc_watch.dart';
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
  Stream<TransactionConfirmation?> watchBySignature(
    TransactionSignature signature,
  ) {
    final snapshots =
        JsonRpcWatch<TransactionConfirmation?>(
          refreshInterval: config.refreshInterval,
        ).watch(
          events: webSocketClient.subscribe({
            signature: SignatureSubscription(signature),
          }),
          // The notification slot is the node's context, not the execution slot.
          onNotification: (_, _) {},
          read: ({required refreshAll}) async {
            try {
              final response = await client.call(
                GetSignatureStatuses(signature),
              );
              return response.result;
            } on Exception catch (error) {
              throw TransactionConfirmationReadFailed(error);
            }
          },
        );
    TransactionConfirmation? previous;
    var hasPrevious = false;
    return snapshots.transform(
      StreamTransformer.fromHandlers(
        handleData: (value, sink) {
          if (hasPrevious && value == previous) return;
          hasPrevious = true;
          previous = value;
          sink.add(value);
          if (value?.confirmationStatus ==
              TransactionConfirmationStatus.finalized) {
            sink.close();
          }
        },
        handleError: (Object error, StackTrace stack, sink) {
          hasPrevious = false;
          sink.addError(error, stack);
        },
      ),
    );
  }
}
