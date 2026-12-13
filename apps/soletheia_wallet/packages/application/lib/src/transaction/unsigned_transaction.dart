import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'unsigned_transaction.freezed.dart';

/// Serialized transaction with an empty signature slot for each signer.
@Freezed(copyWith: false)
sealed class UnsignedTransaction with _$UnsignedTransaction {
  factory UnsignedTransaction(Uint8List bytes) = _UnsignedTransaction;

  UnsignedTransaction._(Uint8List bytes)
    : bytes = Uint8List.fromList(bytes).asUnmodifiableView();

  final Uint8List bytes;
}
