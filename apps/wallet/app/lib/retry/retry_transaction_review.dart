import 'package:application/account.dart';
import 'package:application/transaction.dart';
import 'package:infrastructure/json_rpc.dart';

import 'retry_read.dart';

/// Retry transient RPC reads only. A rejected message needs user attention.
Duration? retryTransactionReview(int attempt, Object error) {
  const nodeUnhealthy = -32005;
  final cause = switch (error) {
    TransactionReviewDestinationFailed(
      cause: TransferCheckedDestinationReadFailed(
        cause: AccountReadFailed(:final cause),
      ),
    ) ||
    TransactionReviewBlockhashFailed(
      cause: BlockhashReadFailed(:final cause),
    ) ||
    TransactionReviewSimulationFailed(
      cause: TransactionSimulationFailed(:final cause),
    ) => cause,
    _ => null,
  };
  return switch (cause) {
    null || JsonRpcInvalidResponse() || JsonRpcRequestCancelled() => null,
    JsonRpcServerError(:final code)
        when code != JsonRpcServerError.minContextSlotNotReached &&
            code != nodeUnhealthy =>
      null,
    JsonRpcHttpError(:final statusCode)
        when statusCode < 500 && statusCode != 408 && statusCode != 429 =>
      null,
    _ => retryRead(attempt, cause),
  };
}
