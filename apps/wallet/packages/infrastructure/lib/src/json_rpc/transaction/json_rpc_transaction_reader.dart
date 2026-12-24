import 'dart:async';

import 'package:application/transaction.dart';

import '../json_rpc_client.dart';
import '../json_rpc_exception.dart';
import 'get_transaction.dart';
import 'json_rpc_transaction_reader_config.dart';

class JsonRpcTransactionReader implements TransactionReader {
  const JsonRpcTransactionReader({
    required this.client,
    this.config = const JsonRpcTransactionReaderConfig(),
  });

  static const _unsupportedVersion = -32015;

  final JsonRpcClient client;
  final JsonRpcTransactionReaderConfig config;

  @override
  Stream<Transaction?> watchBySignature(TransactionSignature signature) {
    late final StreamController<Transaction?> controller;
    Timer? retry;
    var attempt = 0;

    Future<void> read() async {
      try {
        final transaction = await _fetch(
          signature,
          isCancelled: () => !controller.hasListener || controller.isClosed,
        );
        if (!controller.hasListener) return;
        final delays = config.notFoundRetryDelays;
        if (transaction == null && attempt < delays.length) {
          retry = Timer(delays[attempt++], read);
          return;
        }
        controller.add(transaction);
      } on TransactionReaderException catch (error, stack) {
        if (!controller.hasListener) return;
        controller.addError(error, stack);
      }
      await controller.close();
    }

    controller = StreamController(
      onListen: read,
      onCancel: () => retry?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<Transaction?> fetchBySignature(TransactionSignature signature) {
    return _fetch(signature);
  }

  Future<Transaction?> _fetch(
    TransactionSignature signature, {
    bool Function()? isCancelled,
  }) async {
    try {
      final response = await client.call(
        GetTransaction(signature),
        isCancelled: isCancelled,
      );
      return response.result;
    } on TransactionReaderException {
      rethrow;
    } on JsonRpcServerError catch (error) {
      if (error.code == _unsupportedVersion) {
        throw const UnsupportedTransactionVersion();
      }
      throw TransactionReadFailed(error);
    } on Exception catch (error) {
      throw TransactionReadFailed(error);
    }
  }
}
