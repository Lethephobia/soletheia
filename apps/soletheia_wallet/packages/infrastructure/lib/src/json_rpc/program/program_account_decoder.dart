import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/program.dart';

import '../json_rpc_account_data.dart';
import '../json_rpc_exception.dart';

class ProgramAccountDecoder {
  static const programDataHeaderLength = 45;
  static const _upgradeableLoader =
      'BPFLoaderUpgradeab1e11111111111111111111111';

  static AccountAddress? programDataAddress(JsonRpcAccountData account) {
    if (!account.executable || account.owner.toBase58() != _upgradeableLoader) {
      return null;
    }
    final bytes = account.data.bytes;
    if (bytes.length < 36 ||
        ByteData.sublistView(bytes).getUint32(0, Endian.little) != 2) {
      throw const JsonRpcInvalidResponse();
    }
    return AccountAddress(Uint8List.sublistView(bytes, 4, 36));
  }

  static ProgramData readProgramData(AccountAddress address, Uint8List bytes) {
    if (bytes.length < 13) throw const JsonRpcInvalidResponse();
    final data = ByteData.sublistView(bytes);
    if (data.getUint32(0, Endian.little) != 3) {
      throw const JsonRpcInvalidResponse();
    }
    final authority = switch (bytes[12]) {
      0 => null,
      1 when bytes.length >= 45 => AccountAddress(
        Uint8List.sublistView(bytes, 13, 45),
      ),
      _ => throw const JsonRpcInvalidResponse(),
    };
    return ProgramData(
      programdataAddress: address,
      slot: data.getUint64(4, Endian.little),
      upgradeAuthorityAddress: authority,
    );
  }
}
