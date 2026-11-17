import 'dart:convert';
import 'dart:typed_data';

import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:collection/collection.dart';
import 'package:solana_kit_addresses/solana_kit_addresses.dart';

class MetadataAccount {
  const MetadataAccount(this.owner, this.bytes);

  final String owner;
  final Uint8List bytes;

  static const metaplex = 'metaqbxxUerdq28cj1RbAWkYQm3ybzjb6a8bt518x1s';
  static const _metadataPointer = 18;
  static const _tokenMetadata = 19;
  static const _interfaceDiscriminator = [112, 132, 90, 90, 11, 88, 157, 87];

  static Future<String> metaplexAddress(MintAccountAddress mint) async {
    final (address, _) = await getProgramDerivedAddress(
      programAddress: const Address(metaplex),
      seeds: ['metadata', base58.decode(metaplex), mint.value.bytes],
    );
    return address.value;
  }

  /// Extended Token-2022 mints have a padded base, a mint type byte, then TLV.
  Uint8List? _mintExtension(int type) {
    if (owner != TokenProgram.token2022.programId ||
        bytes.length <= 165 ||
        bytes[165] != 1) {
      return null;
    }
    final data = ByteData.sublistView(bytes);
    var offset = 166;
    while (offset + 4 <= bytes.length) {
      final tag = data.getUint16(offset, Endian.little);
      final length = data.getUint16(offset + 2, Endian.little);
      offset += 4;
      if (tag == 0 || offset + length > bytes.length) return null;
      if (tag == type) {
        return Uint8List.sublistView(bytes, offset, offset + length);
      }
      offset += length;
    }
    return null;
  }

  String? get pointer {
    final extension = _mintExtension(_metadataPointer);
    if (extension == null || extension.length != 64) return null;
    final address = Uint8List.sublistView(extension, 32);
    if (address.every((byte) => byte == 0)) return null;
    return base58.encode(address);
  }

  TokenMetadata? read(MintAccountAddress mint) {
    if (owner == metaplex) {
      if (bytes.isEmpty || bytes.first != 4) return null; // MetadataV1
      return _readFields(bytes, 33, mint, TokenMetadataSource.metaplex);
    }
    if (owner == TokenProgram.token2022.programId) {
      final metadata = _mintExtension(_tokenMetadata);
      return metadata == null
          ? null
          : _readFields(
              metadata,
              32,
              mint,
              TokenMetadataSource.token2022Extension,
            );
    }
    // The SPL token-metadata interface uses an 8-byte discriminator and u32 length.
    final data = ByteData.sublistView(bytes);
    var offset = 0;
    while (offset + 12 <= bytes.length) {
      final tag = Uint8List.sublistView(bytes, offset, offset + 8);
      final length = data.getUint32(offset + 8, Endian.little);
      offset += 12;
      if (offset + length > bytes.length) return null;
      if (const ListEquality<int>().equals(tag, _interfaceDiscriminator)) {
        return _readFields(
          Uint8List.sublistView(bytes, offset, offset + length),
          32,
          mint,
          TokenMetadataSource.external,
        );
      }
      offset += length;
    }
    return null;
  }

  static TokenMetadata? _readFields(
    Uint8List bytes,
    int mintOffset,
    MintAccountAddress mint,
    TokenMetadataSource source,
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
      return TokenMetadata(
        source: source,
        name: TokenName(readString()),
        symbol: TokenSymbol(readString()),
        uri: TokenMetadataUri.tryParse(readString()),
      );
    } on FormatException {
      return null;
    }
  }
}
