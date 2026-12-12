import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../token/lamports.dart';
import '../token/mint_account_address.dart';
import '../token/token_account_address.dart';
import '../token/token_amount.dart';
import '../token/token_decimals.dart';
import '../token/token_program.dart';

part 'instruction_draft.freezed.dart';

/// An instruction the wallet can compose before account indices are assigned.
@freezed
sealed class InstructionDraft with _$InstructionDraft {
  const factory InstructionDraft.systemTransfer({
    required AccountAddress from,
    required AccountAddress to,
    required Lamports lamports,
  }) = SystemTransferInstructionDraft;

  /// Transfers base units between token accounts of the same mint.
  const factory InstructionDraft.tokenTransferChecked({
    required TokenProgram tokenProgram,
    required TokenAccountAddress source,
    required MintAccountAddress mint,
    required TokenAccountAddress destination,
    required AccountAddress authority,
    required TokenAmount amount,
    required TokenDecimals decimals,
  }) = TokenTransferCheckedInstructionDraft;

  /// Uses CreateIdempotent for the ATA derived from owner, token program and mint.
  const factory InstructionDraft.createAssociatedTokenAccount({
    required AccountAddress payer,
    required AccountAddress owner,
    required TokenProgram tokenProgram,
    required MintAccountAddress mint,
  }) = CreateAssociatedTokenAccountInstructionDraft;
}
