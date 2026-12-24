import 'dart:typed_data';

import 'package:bs58/bs58.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'transaction_signature_exception.dart';

part 'transaction_signature.freezed.dart';

/// An Ed25519 signature. The first signature identifies the transaction.
@Freezed(copyWith: false)
sealed class TransactionSignature with _$TransactionSignature {
  factory TransactionSignature(Uint8List bytes) = _TransactionSignature;

  factory TransactionSignature.fromBase58(String value) {
    if (value.length > _maxEncodedLength || _invalidCharacter.hasMatch(value)) {
      throw const InvalidTransactionSignatureEncoding();
    }
    return TransactionSignature(base58.decode(value));
  }

  TransactionSignature._(Uint8List bytes) : bytes = _validatedCopy(bytes);

  static const byteLength = 64;
  static const _maxEncodedLength = 88;
  static final _invalidCharacter = RegExp('[^1-9A-HJ-NP-Za-km-z]');

  final Uint8List bytes;

  String toBase58() => base58.encode(bytes);

  static Uint8List _validatedCopy(Uint8List bytes) {
    if (bytes.length != byteLength) {
      throw InvalidTransactionSignatureLength(bytes.length);
    }
    return Uint8List.fromList(bytes).asUnmodifiableView();
  }
}
