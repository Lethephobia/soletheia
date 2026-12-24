import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../nft/nft_asset_id.dart';
import '../token/mint_account_address.dart';
import '../token/token_account_address.dart';
import '../token/token_amount.dart';
import '../token/token_decimals.dart';
import '../token/token_program.dart';
import 'transaction_memo.dart';
import 'transfer_sol_amount.dart';

part 'instruction_draft.freezed.dart';

/// An instruction the wallet can compose before account indices are assigned.
@freezed
sealed class InstructionDraft with _$InstructionDraft {
  /// Transfers a fixed amount or the maximum available SOL.
  const factory InstructionDraft.transferSol({
    required AccountAddress source,
    required AccountAddress destination,
    required TransferSolAmount amount,
  }) = TransferSolInstructionDraft;

  /// Transfers base units between token accounts of the same mint.
  const factory InstructionDraft.transferChecked({
    required TokenProgram tokenProgram,
    required TokenAccountAddress source,
    required MintAccountAddress mint,
    required TokenAccountAddress destination,
    required AccountAddress authority,
    required TokenAmount amount,
    required TokenDecimals decimals,
  }) = TransferCheckedInstructionDraft;

  /// Derives the associated token account from the wallet, token program and mint.
  const factory InstructionDraft.createIdempotent({
    required AccountAddress funder,
    required AccountAddress wallet,
    required TokenProgram tokenProgram,
    required MintAccountAddress mint,
  }) = CreateIdempotentInstructionDraft;

  /// Records a public UTF-8 memo with no additional signers.
  const factory InstructionDraft.memo({
    required TransactionMemo memo,
  }) = MemoInstructionDraft;

  /// Burns base units after verifying the mint's decimals.
  const factory InstructionDraft.burnChecked({
    required TokenProgram tokenProgram,
    required TokenAccountAddress account,
    required MintAccountAddress mint,
    required AccountAddress authority,
    required TokenAmount amount,
    required TokenDecimals decimals,
  }) = BurnCheckedInstructionDraft;

  /// Returns the account's lamports to [destination]. The instruction's
  /// [owner] is the close authority when one is set, otherwise the token owner.
  const factory InstructionDraft.closeAccount({
    required TokenProgram tokenProgram,
    required TokenAccountAddress account,
    required AccountAddress destination,
    required AccountAddress owner,
  }) = CloseAccountInstructionDraft;

  /// Transfers an uncompressed Metaplex Core asset to a new owner.
  const factory InstructionDraft.mplCoreTransferV1({
    required NftAssetId asset,
    AccountAddress? collection,
    required AccountAddress payer,
    required AccountAddress authority,
    required AccountAddress newOwner,
  }) = MplCoreTransferV1InstructionDraft;
}
