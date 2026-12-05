import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:application/token.dart';

import '../json_rpc_account_data.dart';
import '../token/metadata_account.dart';
import '../token/token_account_decoder.dart';
import '../token/token_multisig_account_decoder.dart';

class AccountDecoder {
  static Future<Account> read(
    JsonRpcAccountData info, {
    ProgramData? programData,
  }) async {
    if (info.executable) {
      return Account.program(
        ProgramAccount(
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
    final bytes = info.data.bytes;
    final raw = MetadataAccount(info);
    for (final program in TokenProgram.values) {
      if (info.owner != program.address) continue;
      final multisig = TokenMultisigAccountDecoder(program).read(info);
      if (multisig != null) return Account.tokenMultisig(multisig);
      final mint = raw.readMint();
      if (mint != null) return Account.mint(mint);
      final token = await TokenAccountDecoder(program).read(info);
      if (token != null) return Account.token(token);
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
        return Account.metadata(
          TokenMetadataAccount(
            mint: mint,
            metadata: fields.metadata,
            lamports: info.lamports,
            data: info.data,
          ),
        );
      }
    }
    return Account.otherData(
      OtherDataAccount(
        address: info.address,
        owner: info.owner,
        lamports: info.lamports,
        data: info.data,
      ),
    );
  }
}
