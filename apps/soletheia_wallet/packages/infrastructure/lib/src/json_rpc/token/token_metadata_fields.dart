import 'dart:convert';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/token.dart';

class TokenMetadataFields {
  const TokenMetadataFields({
    required this.mint,
    required this.name,
    required this.symbol,
    required this.uri,
    required this.updateAuthority,
    required this.end,
    required this.additionalMetadata,
  });

  final MintAccountAddress mint;
  final TokenName name;
  final TokenSymbol symbol;
  final TokenMetadataUri? uri;
  final AccountAddress? updateAuthority;
  final int end;
  final TokenAdditionalMetadata additionalMetadata;

  TokenMetadata toMetadata(TokenMetadataSource source, {bool? isMutable}) {
    return TokenMetadata(
      source: source,
      name: name,
      symbol: symbol,
      uri: uri,
      updateAuthority: updateAuthority,
      isMutable: isMutable,
      additionalMetadata: additionalMetadata,
    );
  }

  static TokenMetadataFields? readMetaplex(
    Uint8List bytes,
    MintAccountAddress mint,
  ) {
    return _read(bytes, mint, isMetaplex: true);
  }

  static TokenMetadataFields? readTokenMetadata(
    Uint8List bytes, [
    MintAccountAddress? expectedMint,
  ]) {
    return _read(bytes, expectedMint, isMetaplex: false);
  }

  static TokenMetadataFields? _read(
    Uint8List bytes,
    MintAccountAddress? expectedMint, {
    required bool isMetaplex,
  }) {
    final mintOffset = isMetaplex ? 33 : 32;
    var offset = mintOffset + 32;
    if (bytes.length < offset) return null;
    final mint = MintAccountAddress(
      AccountAddress(Uint8List.sublistView(bytes, mintOffset, offset)),
    );
    if (expectedMint != null && mint != expectedMint) return null;
    final data = ByteData.sublistView(bytes);
    String readString({bool trimPadding = true}) {
      if (offset + 4 > bytes.length) throw const FormatException();
      final length = data.getUint32(offset, Endian.little);
      offset += 4;
      if (offset + length > bytes.length) throw const FormatException();
      final text = utf8.decode(
        Uint8List.sublistView(bytes, offset, offset + length),
      );
      offset += length;
      return trimPadding ? text.replaceFirst(RegExp(r'\x00+$'), '') : text;
    }

    Map<String, String> readAdditionalMetadata() {
      if (offset + 4 > bytes.length) return const {};
      final count = data.getUint32(offset, Endian.little);
      offset += 4;
      if (count > (bytes.length - offset) ~/ 8) return const {};
      final fields = <String, String>{};
      try {
        for (var i = 0; i < count; i++) {
          final key = readString(trimPadding: false);
          fields[key] = readString(trimPadding: false);
        }
      } on FormatException {
        // Preserve the base metadata when an optional pair is malformed.
        return const {};
      }
      return fields;
    }

    try {
      final name = TokenName(readString());
      final symbol = TokenSymbol(readString());
      final uri = TokenMetadataUri.tryParse(readString());
      final authority = Uint8List.sublistView(
        bytes,
        mintOffset - AccountAddress.byteLength,
        mintOffset,
      );
      return TokenMetadataFields(
        mint: mint,
        updateAuthority: isMetaplex || authority.any((byte) => byte != 0)
            ? AccountAddress(authority)
            : null,
        name: name,
        symbol: symbol,
        uri: uri,
        additionalMetadata: isMetaplex
            ? const TokenAdditionalMetadata.empty()
            : TokenAdditionalMetadata(readAdditionalMetadata()),
        end: offset,
      );
    } on FormatException {
      return null;
    }
  }
}
