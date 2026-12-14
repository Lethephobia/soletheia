import 'package:application/network.dart';
import 'package:application/transaction.dart';

import '../json_rpc_client.dart';
import '../json_rpc_exception.dart';
import 'send_transaction.dart';
import 'transaction_execution_error_decoder.dart';

class JsonRpcTransactionSender implements TransactionSender {
  const JsonRpcTransactionSender({required this.client});

  static const _preflightFailure = -32002;

  final JsonRpcClient client;

  @override
  Future<TransactionSignature> send(
    SignedTransaction transaction, {
    required Slot minContextSlot,
  }) async {
    try {
      final response = await client.call(
        SendTransaction(transaction, minContextSlot: minContextSlot),
      );
      return response.result;
    } on JsonRpcServerError catch (error) {
      if (error.code != _preflightFailure) {
        throw TransactionSendRejected(error);
      }
      TransactionExecutionError? err;
      if (error.data case {'err': final raw}) {
        try {
          err = TransactionExecutionErrorDecoder.decode(raw);
        } on Exception {
          // Preserve the preflight rejection even for unknown error payloads.
          throw TransactionPreflightFailed(error);
        }
      }
      throw TransactionPreflightFailed(error, err: err);
    } on Exception catch (error) {
      throw TransactionSendOutcomeUnknown(error);
    }
  }
}
