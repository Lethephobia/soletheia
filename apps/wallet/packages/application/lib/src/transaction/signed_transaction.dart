import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'signed_transaction.freezed.dart';

/// Serialized transaction with all required signatures.
@Freezed(copyWith: false)
sealed class SignedTransaction with _$SignedTransaction {
  factory SignedTransaction(Uint8List bytes) = _SignedTransaction;

  SignedTransaction._(Uint8List bytes)
    : bytes = Uint8List.fromList(bytes).asUnmodifiableView();

  final Uint8List bytes;
}
