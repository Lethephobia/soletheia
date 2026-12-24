import 'package:freezed_annotation/freezed_annotation.dart';

import 'transaction_account_index_exception.dart';

part 'transaction_account_index.freezed.dart';

/// Zero-based index into the combined static and loaded account keys.
@Freezed(copyWith: false)
sealed class TransactionAccountIndex with _$TransactionAccountIndex {
  factory TransactionAccountIndex(int value) = _TransactionAccountIndex;

  TransactionAccountIndex._(this.value) {
    if (value < 0 || value > maxValue) {
      throw TransactionAccountIndexOutOfRange(value);
    }
  }

  static const maxValue = 0xff;

  final int value;
}
