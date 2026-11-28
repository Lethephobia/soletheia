import 'dart:typed_data';

import 'package:bs58/bs58.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'account_address_exception.dart';

part 'account_address.freezed.dart';

/// A 32-byte Solana account address.
@Freezed(copyWith: false)
sealed class AccountAddress with _$AccountAddress {
  factory AccountAddress(Uint8List bytes) = _AccountAddress;

  factory AccountAddress.fromBase58(String value) {
    return AccountAddress(base58.decode(value));
  }

  AccountAddress._(Uint8List bytes) : bytes = _validatedCopy(bytes);

  static const int byteLength = 32;

  final Uint8List bytes;

  String toBase58() => base58.encode(bytes);

  static Uint8List _validatedCopy(Uint8List bytes) {
    if (bytes.length != byteLength) {
      throw InvalidAccountAddressLengthException(bytes.length);
    }
    return Uint8List.fromList(bytes).asUnmodifiableView();
  }
}
