import 'dart:typed_data';

import '../account/account_address.dart';
import '../account/system_account.dart';
import '../token/token_program.dart';
import 'compute_budget_program.dart';

/// Wire tags from the Solana System, Compute Budget and SPL interfaces.
/// These identify the instruction, without validating its arguments.
abstract final class StandardInstructionName {
  static final _associatedToken = AccountAddress.fromBase58(
    'ATokenGPvbdGVxr1b2hvZbsiqW5xWH25efTNsLJA8knL',
  );

  static final _memo = AccountAddress.fromBase58(
    'MemoSq4gqABAXKb96qnH8TysNcWxMyWCqXgDLGmfcHr',
  );

  static const _system = [
    'CreateAccount',
    'Assign',
    'Transfer',
    'CreateAccountWithSeed',
    'AdvanceNonceAccount',
    'WithdrawNonceAccount',
    'InitializeNonceAccount',
    'AuthorizeNonceAccount',
    'Allocate',
    'AllocateWithSeed',
    'AssignWithSeed',
    'TransferWithSeed',
    'UpgradeNonceAccount',
    'CreateAccountAllowPrefund',
  ];

  static const _token = [
    'InitializeMint',
    'InitializeAccount',
    'InitializeMultisig',
    'Transfer',
    'Approve',
    'Revoke',
    'SetAuthority',
    'MintTo',
    'Burn',
    'CloseAccount',
    'FreezeAccount',
    'ThawAccount',
    'TransferChecked',
    'ApproveChecked',
    'MintToChecked',
    'BurnChecked',
    'InitializeAccount2',
    'SyncNative',
    'InitializeAccount3',
    'InitializeMultisig2',
    'InitializeMint2',
    'GetAccountDataSize',
    'InitializeImmutableOwner',
    'AmountToUiAmount',
    'UiAmountToAmount',
  ];

  static String? lookup(AccountAddress programId, Uint8List data) {
    if (programId == _memo) return 'Memo';
    if (programId == SystemAccount.programId) {
      if (data.length < 4) return null;
      final tag = ByteData.sublistView(data).getUint32(0, Endian.little);
      return _system.elementAtOrNull(tag);
    }
    if (programId == ComputeBudgetProgram.programId) {
      return switch (data.firstOrNull) {
        ComputeBudgetProgram.requestHeapFrame => 'RequestHeapFrame',
        2 => 'SetComputeUnitLimit',
        3 => 'SetComputeUnitPrice',
        4 => 'SetLoadedAccountsDataSizeLimit',
        _ => null,
      };
    }
    if (programId == _associatedToken) {
      return switch (data.firstOrNull) {
        null || 0 => 'Create',
        1 => 'CreateIdempotent',
        2 => 'RecoverNested',
        _ => null,
      };
    }
    if (data.isNotEmpty &&
        (programId == TokenProgram.original.address ||
            programId == TokenProgram.token2022.address)) {
      return switch (data.first) {
        38 => 'WithdrawExcessLamports',
        45 => 'UnwrapLamports',
        255 => 'Batch',
        final tag => _token.elementAtOrNull(tag),
      };
    }
    return null;
  }
}
