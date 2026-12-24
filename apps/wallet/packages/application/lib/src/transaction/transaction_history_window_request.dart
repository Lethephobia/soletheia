import 'package:freezed_annotation/freezed_annotation.dart';

import 'transaction_history_window_limit.dart';
import 'transaction_signature.dart';

part 'transaction_history_window_request.freezed.dart';

@Freezed(copyWith: false)
sealed class TransactionHistoryWindowRequest
    with _$TransactionHistoryWindowRequest {
  const factory TransactionHistoryWindowRequest.latest({
    @Default(TransactionHistoryWindowLimit.standard)
    TransactionHistoryWindowLimit limit,
  }) = LatestTransactionHistory;

  const factory TransactionHistoryWindowRequest.olderThan(
    TransactionSignature cursor, {
    @Default(TransactionHistoryWindowLimit.standard)
    TransactionHistoryWindowLimit limit,
  }) = OlderTransactionHistory;

  const factory TransactionHistoryWindowRequest.newerThan(
    TransactionSignature cursor, {
    @Default(TransactionHistoryWindowLimit.standard)
    TransactionHistoryWindowLimit limit,
  }) = NewerTransactionHistory;
}
