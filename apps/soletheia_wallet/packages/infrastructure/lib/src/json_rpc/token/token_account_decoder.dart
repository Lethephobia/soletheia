import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:solana_kit_addresses/solana_kit_addresses.dart';

import '../json_rpc_account_data.dart';
import 'token_multisig_account_decoder.dart';

class TokenAccountDecoder {
  TokenAccountDecoder(this.program);

  final TokenProgram program;
  static const _associatedTokenProgram = Address(
    'ATokenGPvbdGVxr1b2hvZbsiqW5xWH25efTNsLJA8knL',
  );
  final _associated = <(AccountAddress, MintAccountAddress), String>{};

  Future<TokenAccount?> read(JsonRpcAccountData account) async {
    if (account.executable || account.owner != program.address) return null;
    final bytes = account.bytes;
    // Token-2022 shares the base layouts. Extended accounts carry an account
    // type after the base, and the 355-byte multisig layout has no type tag.
    if (bytes.length != 165 &&
        (program != TokenProgram.token2022 ||
            bytes.length <= 165 ||
            bytes.length == TokenMultisigAccountDecoder.byteLength ||
            bytes[165] != 2)) {
      return null;
    }
    final data = ByteData.sublistView(bytes);
    final delegateTag = data.getUint32(72, Endian.little);
    final nativeTag = data.getUint32(109, Endian.little);
    final closeAuthorityTag = data.getUint32(129, Endian.little);
    if ((bytes[108] != 1 && bytes[108] != 2) ||
        delegateTag > 1 ||
        nativeTag > 1 ||
        closeAuthorityTag > 1) {
      return null;
    }
    final owner = AccountAddress(Uint8List.sublistView(bytes, 32, 64));
    final mint = MintAccountAddress(
      AccountAddress(Uint8List.sublistView(bytes, 0, 32)),
    );
    final associated = _associated[(owner, mint)] ??=
        (await getProgramDerivedAddress(
          programAddress: _associatedTokenProgram,
          seeds: [owner.bytes, program.address.bytes, mint.value.bytes],
        )).$1.value;
    return TokenAccount(
      address: TokenAccountAddress(account.address),
      lamports: account.lamports,
      data: account.data,
      owner: owner,
      frozen: bytes[108] == 2,
      delegate: delegateTag == 1
          ? AccountAddress(Uint8List.sublistView(bytes, 76, 108))
          : null,
      isNative: nativeTag == 1 ? Lamports(_u64(data, 113)) : null,
      delegatedAmount: TokenAmount(_u64(data, 121)),
      closeAuthority: closeAuthorityTag == 1
          ? AccountAddress(Uint8List.sublistView(bytes, 133, 165))
          : null,
      program: program,
      mint: mint,
      amount: TokenAmount(_u64(data, 64)),
      isAssociated: account.address.toBase58() == associated,
    );
  }

  static BigInt _u64(ByteData data, int offset) {
    return BigInt.from(data.getUint64(offset, Endian.little)).toUnsigned(64);
  }
}
