import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:collection/collection.dart';
import 'package:solana_kit_addresses/solana_kit_addresses.dart';

import '../json_rpc_account_data.dart';
import 'mint_extension_decoder.dart';
import 'token_metadata_fields.dart';
import 'token_multisig_account_decoder.dart';

class MetadataAccount {
  const MetadataAccount(this.account);

  final JsonRpcAccountData account;

  String get owner => account.owner.toBase58();
  Uint8List get bytes => account.bytes;

  static const metaplex = TokenMetadataSource.metaplexProgramId;

  static Future<String> metaplexAddress(
    MintAccountAddress mint, {
    bool edition = false,
  }) async {
    final (address, _) = await getProgramDerivedAddress(
      programAddress: const Address(metaplex),
      seeds: [
        'metadata',
        base58.decode(metaplex),
        mint.value.bytes,
        if (edition) 'edition',
      ],
    );
    return address.value;
  }

  MintAccount? readMint() {
    if (account.executable) return null;
    final address = MintAccountAddress(account.address);
    final program = TokenProgram.values.firstWhereOrNull(
      (value) => value.address == account.owner,
    );
    if (program == null || bytes.length < 82 || bytes[45] != 1) return null;
    if (bytes.length != 82 &&
        (program != TokenProgram.token2022 ||
            bytes.length == TokenMultisigAccountDecoder.byteLength ||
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
      lamports: account.lamports,
      data: account.data,
      address: address,
      program: program,
      decimals: TokenDecimals(bytes[44]),
      supply: TokenAmount(supply),
      extensions: bytes.length > 165
          ? MintExtensionDecoder.read(bytes, address)
          : const [],
      mintAuthority: mintAuthorityTag == 1
          ? AccountAddress(Uint8List.sublistView(bytes, 4, 36))
          : null,
      freezeAuthority: freezeAuthorityTag == 1
          ? AccountAddress(Uint8List.sublistView(bytes, 50, 82))
          : null,
    );
  }

  static TokenMetadata? readEmitted(
    Uint8List bytes,
    MintAccountAddress mint,
    TokenMetadataSource source,
  ) {
    return TokenMetadataFields.readTokenMetadata(
      bytes,
      mint,
    )?.toMetadata(source);
  }

  ({TokenMetadata metadata, bool? isNonFungible})? readMetaplex(
    MintAccountAddress mint,
    TokenMetadataSource source,
  ) {
    if (owner != metaplex || bytes.isEmpty || bytes.first != 4) return null;
    final fields = TokenMetadataFields.readMetaplex(bytes, mint);
    if (fields == null) return null;
    final flags = _readMetaplexFlags(fields.end);
    return (
      metadata: fields.toMetadata(source, isMutable: flags?.isMutable),
      isNonFungible: flags?.isNonFungible,
    );
  }

  ({bool? isMutable, bool? isNonFungible})? _readMetaplexFlags(int offset) {
    final data = ByteData.sublistView(bytes);
    offset += 2; // sellerFeeBasisPoints
    if (offset >= bytes.length) return null;
    final creatorsTag = bytes[offset++];
    if (creatorsTag == 1) {
      if (offset + 4 > bytes.length) return null;
      final count = data.getUint32(offset, Endian.little);
      offset += 4 + 34 * count; // public key, verified flag, and share
    } else if (creatorsTag != 0) {
      return null;
    }
    if (offset + 2 > bytes.length) return null;
    final isMutable = switch (bytes[offset + 1]) {
      0 => false,
      1 => true,
      _ => null,
    };
    return (
      isMutable: isMutable,
      isNonFungible: _readTokenStandard(offset + 2),
    );
  }

  bool? _readTokenStandard(int offset) {
    if (offset >= bytes.length) return null;
    final nonceTag = bytes[offset++];
    if (nonceTag > 1) return null;
    offset += nonceTag;
    if (offset + 2 > bytes.length || bytes[offset] != 1) return null;
    return switch (bytes[offset + 1]) {
      0 ||
      3 ||
      4 ||
      5 => true, // NonFungible and its editions, including programmable NFTs.
      1 || 2 => false, // FungibleAsset or Fungible
      _ => null,
    };
  }

  /// EditionV1 and MasterEditionV1/V2 accounts identify pre-tokenStandard NFTs.
  bool get isMetaplexEdition {
    return owner == metaplex &&
        bytes.isNotEmpty &&
        (bytes.first == 1 || bytes.first == 2 || bytes.first == 6);
  }
}
