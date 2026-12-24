import 'dart:convert';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:application/token.dart';

import '../json_rpc_account_data.dart';

class MplCoreAssetAccountDecoder {
  const MplCoreAssetAccountDecoder();

  static const _assetV1 = 1;

  MplCoreAssetAccount? read(JsonRpcAccountData account) {
    final bytes = account.bytes;
    if (account.executable ||
        account.owner != NftStandard.coreProgram ||
        bytes.isEmpty ||
        bytes.first != _assetV1) {
      return null;
    }

    var offset = 1;
    Uint8List take(int length) {
      if (length > bytes.length - offset) throw const FormatException();
      final start = offset;
      offset += length;
      return Uint8List.sublistView(bytes, start, offset);
    }

    AccountAddress readAddress() =>
        AccountAddress(take(AccountAddress.byteLength));

    String readString() {
      final length = ByteData.sublistView(take(4)).getUint32(0, Endian.little);
      return utf8.decode(take(length));
    }

    // Borsh BaseAssetV1 ends at seq. Plugin data can follow this prefix.
    try {
      final owner = readAddress();
      final updateAuthority = switch (take(1).first) {
        0 => const MplCoreUpdateAuthority.none(),
        1 => MplCoreUpdateAuthority.address(readAddress()),
        2 => MplCoreUpdateAuthority.collection(readAddress()),
        _ => throw const FormatException(),
      };
      final name = TokenName(readString());
      final uri = TokenMetadataUri.tryParse(readString());
      final seq = switch (take(1).first) {
        0 => null,
        1 => MplCoreAssetSequence(
          BigInt.from(
            ByteData.sublistView(take(8)).getUint64(0, Endian.little),
          ).toUnsigned(64),
        ),
        _ => throw const FormatException(),
      };
      return MplCoreAssetAccount(
        address: NftAssetId(account.address),
        lamports: account.lamports,
        data: account.data,
        owner: owner,
        updateAuthority: updateAuthority,
        name: name,
        uri: uri,
        seq: seq,
      );
    } on FormatException {
      return null;
    }
  }
}
