import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../token/token_account.dart';
import '../token/token_amount.dart';
import 'instruction_draft.dart';
import 'transaction_config_draft.dart';

part 'transaction_draft.freezed.dart';

/// A fee payer, ordered instructions and the requested message settings.
@freezed
final class TransactionDraft with _$TransactionDraft {
  TransactionDraft({
    required this.feePayer,
    List<InstructionDraft> instructions = const [],
    TransactionConfigDraft? config,
  }) : instructions = List.unmodifiable(instructions),
       config = config ?? const TransactionConfigDraft();

  final AccountAddress feePayer;
  final List<InstructionDraft> instructions;
  final TransactionConfigDraft config;

  /// Estimates the balance after these instructions, before simulation.
  TokenAmount? remainingTokenAmount(TokenAccount token) {
    var remaining = token.amount.value;
    for (final instruction in instructions) {
      if (instruction is CloseAccountInstructionDraft &&
          instruction.account == token.address) {
        return null;
      }
      if (instruction is BurnCheckedInstructionDraft &&
          instruction.account == token.address &&
          instruction.mint == token.mint &&
          instruction.tokenProgram == token.program) {
        remaining -= instruction.amount.value;
      }
      if (instruction is TransferCheckedInstructionDraft &&
          instruction.mint == token.mint &&
          instruction.tokenProgram == token.program) {
        if (instruction.source == token.address) {
          remaining -= instruction.amount.value;
        }
        if (instruction.destination == token.address) {
          remaining += instruction.amount.value;
        }
      }
      if (remaining.isNegative) return null;
    }
    return TokenAmount(remaining);
  }
}
