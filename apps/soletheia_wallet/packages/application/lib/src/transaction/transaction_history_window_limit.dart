import 'package:freezed_annotation/freezed_annotation.dart';

import 'transaction_history_window_limit_exception.dart';

part 'transaction_history_window_limit.freezed.dart';

@Freezed(copyWith: false)
final class TransactionHistoryWindowLimit with _$TransactionHistoryWindowLimit {
  factory TransactionHistoryWindowLimit(int value) {
    if (value < 1 || value > maxValue) {
      throw InvalidTransactionHistoryWindowLimit(value);
    }
    return TransactionHistoryWindowLimit._(value);
  }

  const TransactionHistoryWindowLimit._(this.value);

  static const standard = TransactionHistoryWindowLimit._(30);
  static const maxValue = 1000;

  final int value;
}
