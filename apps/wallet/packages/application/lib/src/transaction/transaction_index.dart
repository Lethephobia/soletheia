import 'package:freezed_annotation/freezed_annotation.dart';

import 'transaction_index_exception.dart';

part 'transaction_index.freezed.dart';

/// The zero-based position of a transaction in its block.
@Freezed(copyWith: false)
sealed class TransactionIndex with _$TransactionIndex {
  factory TransactionIndex(int value) = _TransactionIndex;

  TransactionIndex._(this.value) {
    if (value < 0 || value > 0xffffffff) {
      throw TransactionIndexOutOfRange(value);
    }
  }

  final int value;
}
