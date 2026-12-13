import 'dart:typed_data';

import 'package:bs58/bs58.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'recent_blockhash_exception.dart';

part 'recent_blockhash.freezed.dart';

/// The 32-byte recent blockhash used as the transaction lifetime specifier.
@Freezed(copyWith: false)
sealed class RecentBlockhash with _$RecentBlockhash {
  factory RecentBlockhash(Uint8List bytes) = _RecentBlockhash;

  factory RecentBlockhash.fromBase58(String value) {
    if (value.length > _maxEncodedLength || _invalidCharacter.hasMatch(value)) {
      throw const InvalidRecentBlockhashEncoding();
    }
    return RecentBlockhash(base58.decode(value));
  }

  RecentBlockhash._(Uint8List bytes) : bytes = _validatedCopy(bytes);

  static const byteLength = 32;
  static const _maxEncodedLength = 44;
  static final _invalidCharacter = RegExp('[^1-9A-HJ-NP-Za-km-z]');

  final Uint8List bytes;

  String toBase58() => base58.encode(bytes);

  static Uint8List _validatedCopy(Uint8List bytes) {
    if (bytes.length != byteLength) {
      throw InvalidRecentBlockhashLength(bytes.length);
    }
    return Uint8List.fromList(bytes).asUnmodifiableView();
  }
}
