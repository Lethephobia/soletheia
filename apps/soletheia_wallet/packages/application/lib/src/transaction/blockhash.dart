import 'dart:typed_data';

import 'package:bs58/bs58.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'blockhash_exception.dart';

part 'blockhash.freezed.dart';

/// A 32-byte Solana blockhash.
@Freezed(copyWith: false)
sealed class Blockhash with _$Blockhash {
  factory Blockhash(Uint8List bytes) = _Blockhash;

  factory Blockhash.fromBase58(String value) {
    if (value.length > _maxEncodedLength || _invalidCharacter.hasMatch(value)) {
      throw const InvalidBlockhashEncoding();
    }
    return Blockhash(base58.decode(value));
  }

  Blockhash._(Uint8List bytes) : bytes = _validatedCopy(bytes);

  static const byteLength = 32;
  static const _maxEncodedLength = 44;
  static final _invalidCharacter = RegExp('[^1-9A-HJ-NP-Za-km-z]');

  final Uint8List bytes;

  String toBase58() => base58.encode(bytes);

  static Uint8List _validatedCopy(Uint8List bytes) {
    if (bytes.length != byteLength) {
      throw InvalidBlockhashLength(bytes.length);
    }
    return Uint8List.fromList(bytes).asUnmodifiableView();
  }
}
