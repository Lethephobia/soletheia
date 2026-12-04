import 'package:freezed_annotation/freezed_annotation.dart';

import 'transaction_count_exception.dart';

part 'transaction_count.freezed.dart';

/// The number of transactions processed since genesis.
@Freezed(copyWith: false)
sealed class TransactionCount with _$TransactionCount {
  factory TransactionCount(BigInt value) = _TransactionCount;

  TransactionCount._(this.value) {
    if (value.isNegative || value.bitLength > 64) {
      throw TransactionCountOutOfRange(value);
    }
  }

  final BigInt value;
}
