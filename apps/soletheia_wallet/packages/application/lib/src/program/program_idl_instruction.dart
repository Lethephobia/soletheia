import 'package:freezed_annotation/freezed_annotation.dart';

import 'program_idl_discriminator.dart';
import 'program_idl_discriminator_rule.dart';
import 'program_idl_entry_id.dart';
import 'program_idl_field.dart';
import 'program_idl_instruction_account.dart';
import 'program_idl_remaining_accounts.dart';
import 'program_idl_type.dart';

part 'program_idl_instruction.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramIdlInstruction with _$ProgramIdlInstruction {
  const ProgramIdlInstruction._();

  ProgramIdlEntryId get id => ProgramIdlEntryId.fromInstruction(this);

  const factory ProgramIdlInstruction.anchor({
    required String name,
    @Default([]) List<String> docs,
    ProgramIdlDiscriminator? discriminator,
    @Default([]) List<ProgramIdlInstructionAccount> accounts,
    @Default([]) List<ProgramIdlField> args,
    ProgramIdlType? returns,
  }) = AnchorIdlInstruction;

  const factory ProgramIdlInstruction.codama({
    required String name,
    @Default([]) List<String> parents,
    @Default([]) List<String> docs,
    @Default([]) List<ProgramIdlDiscriminatorRule> discriminators,
    @Default([]) List<ProgramIdlInstructionAccount> accounts,
    @Default([]) List<ProgramIdlField> arguments,
    @Default([]) List<ProgramIdlField> extraArguments,
    @Default([]) List<ProgramIdlRemainingAccounts> remainingAccounts,
    @Default([]) List<ProgramIdlInstruction> subInstructions,
    @Default('programId') String optionalAccountStrategy,
  }) = CodamaIdlInstruction;
}
