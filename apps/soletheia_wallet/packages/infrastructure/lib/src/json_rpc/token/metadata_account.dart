import 'dart:convert';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:collection/collection.dart';
import 'package:solana_kit_addresses/solana_kit_addresses.dart';

class MetadataAccount {
  const MetadataAccount(this.owner, this.bytes);

  final String owner;
  final Uint8List bytes;

  static const metaplex = TokenMetadataSource.metaplexProgramId;
  static const _metadataPointer = 18;
  static const _tokenMetadata = 19;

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

  MintAccount? readMint(MintAccountAddress address) {
    final program = TokenProgram.values.firstWhereOrNull(
      (value) => value.programId == owner,
    );
    if (program == null || bytes.length < 82 || bytes[45] != 1) return null;
    if (bytes.length != 82 &&
        (program != TokenProgram.token2022 ||
            bytes.length <= 165 ||
            bytes[165] != 1)) {
      return null;
    }
    final data = ByteData.sublistView(bytes);
    final mintAuthorityTag = data.getUint32(0, Endian.little);
    final freezeAuthorityTag = data.getUint32(46, Endian.little);
    if (mintAuthorityTag > 1 || freezeAuthorityTag > 1) return null;

    final supply = BigInt.from(data.getUint64(36, Endian.little))
        .toUnsigned(64);
    return MintAccount(
      address: address,
      program: program,
      decimals: TokenDecimals(bytes[44]),
      supply: TokenAmount(supply),
      mintAuthority: mintAuthorityTag == 1
          ? AccountAddress(Uint8List.sublistView(bytes, 4, 36))
          : null,
      freezeAuthority: freezeAuthorityTag == 1
          ? AccountAddress(Uint8List.sublistView(bytes, 50, 82))
          : null,
    );
  }

  String? get pointer {
    final extension = _mintExtension(_metadataPointer);
    if (extension == null || extension.length != 64) return null;
    final address = Uint8List.sublistView(extension, 32);
    if (address.every((byte) => byte == 0)) return null;
    return base58.encode(address);
  }

  TokenMetadata? read(MintAccountAddress mint, TokenMetadataSource source) {
    if (owner == metaplex) {
      if (bytes.isEmpty || bytes.first != 4) return null; // MetadataV1
      return _readFields(bytes, 33, mint, source);
    }
    if (owner == TokenProgram.token2022.programId) {
      final metadata = _mintExtension(_tokenMetadata);
      return metadata == null ? null : _readFields(metadata, 32, mint, source);
    }
    return null;
  }

  static TokenMetadata? readEmitted(
    Uint8List bytes,
    MintAccountAddress mint,
    TokenMetadataSource source,
  ) {
    return _readFields(bytes, 32, mint, source);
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
