import 'dart:convert';
import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

import 'ae_ciphertext_exception.dart';

part 'ae_ciphertext.freezed.dart';

/// The serialized authenticated-encryption ciphertext used by Token-2022.
@Freezed(copyWith: false)
sealed class AeCiphertext with _$AeCiphertext {
  factory AeCiphertext(Uint8List bytes) = _AeCiphertext;

  AeCiphertext._(Uint8List bytes) : bytes = _validatedCopy(bytes);

  static const byteLength = 36;

  final Uint8List bytes;

  String toBase64() => base64Encode(bytes);

  static Uint8List _validatedCopy(Uint8List bytes) {
    if (bytes.length != byteLength) {
      throw InvalidAeCiphertextLength(bytes.length);
    }
    return Uint8List.fromList(bytes).asUnmodifiableView();
  }
}
