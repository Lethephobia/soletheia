import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/token.dart';

import '../json_rpc_account_data.dart';

class TokenMultisigAccountDecoder {
  const TokenMultisigAccountDecoder(this.program);

  final TokenProgram program;
  static const _maxSigners = 11;
  static const _signersOffset = 3; // m, n, is_initialized
  static const byteLength =
      _signersOffset + _maxSigners * AccountAddress.byteLength;

  TokenMultisigAccount? read(JsonRpcAccountData account) {
    final bytes = account.bytes;
    if (account.executable ||
        account.owner != program.address ||
        bytes.length != byteLength ||
        bytes[2] != 1) {
      return null;
    }
    final required = bytes[0];
    final count = bytes[1];
    if (required < 1 || required > count || count > _maxSigners) return null;

    final signers = <AccountAddress>[];
    var offset = _signersOffset;
    for (var i = 0; i < count; i++) {
      final end = offset + AccountAddress.byteLength;
      signers.add(AccountAddress(Uint8List.sublistView(bytes, offset, end)));
      offset = end;
    }
    return TokenMultisigAccount(
      address: account.address,
      program: program,
      lamports: account.lamports,
      data: account.data,
      numRequiredSigners: required,
      signers: signers,
    );
  }
}
