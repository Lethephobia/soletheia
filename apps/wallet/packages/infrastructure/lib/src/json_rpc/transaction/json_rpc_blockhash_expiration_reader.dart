import 'dart:async';

import 'package:application/network.dart';
import 'package:application/transaction.dart';

import '../json_rpc_client.dart';
import 'get_block_height.dart';
import 'json_rpc_blockhash_expiration_reader_config.dart';

class JsonRpcBlockhashExpirationReader implements BlockhashExpirationReader {
  const JsonRpcBlockhashExpirationReader({
    required this.client,
    this.config = const JsonRpcBlockhashExpirationReaderConfig(),
  });

  final JsonRpcClient client;
  final JsonRpcBlockhashExpirationReaderConfig config;

  @override
  Stream<bool> watch({required BlockHeight lastValidBlockHeight}) {
    late final StreamController<bool> controller;
    Timer? timer;
    var attempt = 0;
    var reportedValid = false;

    Future<void> read() async {
      try {
        final response = await client.call(
          const GetBlockHeight(),
          isCancelled: () => !controller.hasListener,
        );
        if (!controller.hasListener) return;
        if (response.result.value > lastValidBlockHeight.value) {
          controller.add(true);
          await controller.close();
          return;
        }
        if (!reportedValid) controller.add(false);
        reportedValid = true;
        attempt = 0;
        timer = Timer(config.refreshInterval, read);
      } on Exception catch (error, stack) {
        if (!controller.hasListener) return;
        reportedValid = false;
        controller.addError(BlockhashExpirationReadFailed(error), stack);
        final delays = config.retryDelays;
        final delay = delays.isEmpty
            ? config.refreshInterval
            : delays[(attempt++).clamp(0, delays.length - 1)];
        timer = Timer(delay, read);
      }
    }

    controller = StreamController(
      onListen: read,
      onCancel: () => timer?.cancel(),
    );
    return controller.stream;
  }
}
