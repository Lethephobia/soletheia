import 'dart:convert';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:application/token.dart';

import '../json_rpc_account_data.dart';
import '../nft/mpl_core_asset_account_decoder.dart';
import '../token/metadata_account.dart';
import '../token/token_account_decoder.dart';
import '../token/token_multisig_account_decoder.dart';

class AccountDecoder {
  const AccountDecoder(this.addressDeriver);

  final AssociatedTokenAccountAddressDeriver addressDeriver;

  Future<Account> read(
    JsonRpcAccountData info, {
    ProgramData? programData,
  }) async {
    if (info.executable) {
      if (info.owner == ProgramAccount.nativeLoaderId) {
        return Account.program(
          ProgramAccount.builtin(
            address: info.address,
            lamports: info.lamports,
            data: info.data,
            name: _builtinName(info.bytes),
          ),
        );
      }
      return Account.program(
        ProgramAccount.deployed(
          address: info.address,
          owner: info.owner,
          lamports: info.lamports,
          data: info.data,
          programData: programData,
        ),
      );
    }
    if (info.owner == SystemAccount.programId) {
      return Account.system(
        SystemAccount(
          address: info.address,
          lamports: info.lamports,
          data: info.data,
        ),
      );
    }
    return Account.data(await _readData(info));
  }

  Future<DataAccount> _readData(JsonRpcAccountData info) async {
    final asset = const MplCoreAssetAccountDecoder().read(info);
    if (asset != null) return DataAccount.mplCoreAsset(asset);
    final bytes = info.data.bytes;
    final raw = MetadataAccount(info);
    for (final program in TokenProgram.values) {
      if (info.owner != program.address) continue;
      final multisig = TokenMultisigAccountDecoder(program).read(info);
      if (multisig != null) return DataAccount.tokenMultisig(multisig);
      final mint = raw.readMint();
      if (mint != null) return DataAccount.mint(mint);
      final token = await TokenAccountDecoder(
        program,
        addressDeriver,
      ).read(info);
      if (token != null) return DataAccount.token(token);
      break;
    }
    if (raw.owner == MetadataAccount.metaplex &&
        bytes.length >= 65 &&
        bytes.first == 4) {
      final mint = MintAccountAddress(
        AccountAddress(Uint8List.sublistView(bytes, 33, 65)),
      );
      final fields = raw.readMetaplex(
        mint,
        TokenMetadataSource.metaplex(address: info.address, owner: info.owner),
      );
      if (fields != null) {
        return DataAccount.metadata(
          TokenMetadataAccount(
            mint: mint,
            metadata: fields.metadata,
            lamports: info.lamports,
            data: info.data,
          ),
        );
      }
    }
    return DataAccount.other(
      OtherDataAccount(
        address: info.address,
        owner: info.owner,
        lamports: info.lamports,
        data: info.data,
      ),
    );
  }

  static ProgramName? _builtinName(Uint8List bytes) {
    try {
      final name = utf8.decode(bytes);
      if (name.trim().isEmpty || name.contains(RegExp(r'[\x00-\x1f\x7f]'))) {
        return null;
      }
      return ProgramName(name);
    } on FormatException {
      return null;
    }
  }
}
