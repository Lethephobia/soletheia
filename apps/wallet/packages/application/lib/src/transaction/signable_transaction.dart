import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'signable_transaction.freezed.dart';

/// Serialized transaction awaiting one or more signatures.
@Freezed(copyWith: false)
sealed class SignableTransaction with _$SignableTransaction {
  factory SignableTransaction(Uint8List bytes) = _SignableTransaction;

  SignableTransaction._(Uint8List bytes)
    : bytes = Uint8List.fromList(bytes).asUnmodifiableView();

  final Uint8List bytes;
}
