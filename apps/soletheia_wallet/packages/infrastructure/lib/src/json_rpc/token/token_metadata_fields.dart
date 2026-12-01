import 'dart:convert';
import 'dart:typed_data';

import 'package:application/token.dart';
import 'package:collection/collection.dart';

class TokenMetadataFields {
  const TokenMetadataFields({
    required this.name,
    required this.symbol,
    required this.uri,
    required this.end,
  });

  final TokenName name;
  final TokenSymbol symbol;
  final TokenMetadataUri? uri;
  final int end;

  TokenMetadata toMetadata(TokenMetadataSource source) {
    return TokenMetadata(source: source, name: name, symbol: symbol, uri: uri);
  }

  static TokenMetadataFields? read(
    Uint8List bytes,
    int mintOffset,
    MintAccountAddress mint,
  ) {
    var offset = mintOffset + 32;
    if (bytes.length < offset ||
        !const ListEquality<int>().equals(
          Uint8List.sublistView(bytes, mintOffset, offset),
          mint.value.bytes,
        )) {
      return null;
    }
    final data = ByteData.sublistView(bytes);
    String readString() {
      if (offset + 4 > bytes.length) throw const FormatException();
      final length = data.getUint32(offset, Endian.little);
      offset += 4;
      if (offset + length > bytes.length) throw const FormatException();
      final text = utf8.decode(
        Uint8List.sublistView(bytes, offset, offset + length),
      );
      offset += length;
      return text.replaceFirst(RegExp(r'\x00+$'), '');
    }

    try {
      return TokenMetadataFields(
        name: TokenName(readString()),
        symbol: TokenSymbol(readString()),
        uri: TokenMetadataUri.tryParse(readString()),
        end: offset,
      );
    } on FormatException {
      return null;
    }
  }
}
