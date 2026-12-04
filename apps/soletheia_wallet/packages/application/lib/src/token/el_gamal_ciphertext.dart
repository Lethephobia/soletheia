import 'dart:convert';
import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

import 'el_gamal_ciphertext_exception.dart';

part 'el_gamal_ciphertext.freezed.dart';

/// The serialized ElGamal ciphertext used by Token-2022.
@Freezed(copyWith: false)
sealed class ElGamalCiphertext with _$ElGamalCiphertext {
  factory ElGamalCiphertext(Uint8List bytes) = _ElGamalCiphertext;

  ElGamalCiphertext._(Uint8List bytes) : bytes = _validatedCopy(bytes);

  static const byteLength = 64;

  final Uint8List bytes;

  String toBase64() => base64Encode(bytes);

  static Uint8List _validatedCopy(Uint8List bytes) {
    if (bytes.length != byteLength) {
      throw InvalidElGamalCiphertextLength(bytes.length);
    }
    return Uint8List.fromList(bytes).asUnmodifiableView();
  }
}
