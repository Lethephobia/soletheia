import 'package:application/account.dart';
import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:soletheia/retry/retry_transaction_review.dart';

void main() {
  test(
    'backs off on transient errors while checking destinations or simulating',
    () {
      const busy = JsonRpcHttpError(429);
      const behind = JsonRpcServerError(
        JsonRpcServerError.minContextSlotNotReached,
        '',
        null,
      );
      for (final failure in [
        const TransactionReviewBlockhashFailed(BlockhashReadFailed(busy)),
        const TransactionReviewDestinationFailed(
          TransferCheckedDestinationReadFailed(AccountReadFailed(busy)),
        ),
        const TransactionReviewSimulationFailed(
          TransactionSimulationFailed(behind),
        ),
      ]) {
        expect(retryTransactionReview(0, failure), const Duration(seconds: 1));
        expect(retryTransactionReview(1, failure), const Duration(seconds: 2));
        expect(
          retryTransactionReview(20, failure),
          const Duration(seconds: 30),
        );
      }
    },
  );

  test('stops on invalid requests, unsupported responses and draft errors', () {
    for (final cause in [
      const JsonRpcHttpError(400),
      const JsonRpcServerError(-32602, 'Invalid params', null),
      const JsonRpcInvalidResponse(),
      const JsonRpcRequestCancelled(),
    ]) {
      final failure = TransactionReviewSimulationFailed(
        TransactionSimulationFailed(cause),
      );
      expect(retryTransactionReview(0, failure), isNull);
    }
    expect(retryTransactionReview(0, const MissingReviewFee()), isNull);
    expect(
      retryTransactionReview(0, InvalidReviewDestination(InstructionIndex(0))),
      isNull,
    );
  });
}
