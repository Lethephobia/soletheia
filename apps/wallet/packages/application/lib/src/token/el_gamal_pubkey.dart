import 'dart:convert';
import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

import 'el_gamal_pubkey_exception.dart';

part 'el_gamal_pubkey.freezed.dart';

/// The serialized ElGamal public key used by Token-2022.
@Freezed(copyWith: false)
sealed class ElGamalPubkey with _$ElGamalPubkey {
  factory ElGamalPubkey(Uint8List bytes) = _ElGamalPubkey;

  ElGamalPubkey._(Uint8List bytes) : bytes = _validatedCopy(bytes);

  static const byteLength = 32;

  final Uint8List bytes;

  String toBase64() => base64Encode(bytes);

  static Uint8List _validatedCopy(Uint8List bytes) {
    if (bytes.length != byteLength) {
      throw InvalidElGamalPubkeyLength(bytes.length);
    }
    return Uint8List.fromList(bytes).asUnmodifiableView();
  }
}
