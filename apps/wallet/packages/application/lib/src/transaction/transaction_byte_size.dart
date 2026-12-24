import 'package:freezed_annotation/freezed_annotation.dart';

import 'transaction_byte_size_exception.dart';

part 'transaction_byte_size.freezed.dart';

@Freezed(copyWith: false)
sealed class TransactionByteSize with _$TransactionByteSize {
  factory TransactionByteSize(int value) = _TransactionByteSize;

  TransactionByteSize._(this.value) {
    if (value.isNegative || value.bitLength > 32) {
      throw TransactionByteSizeOutOfRange(value);
    }
  }

  final int value;
}
