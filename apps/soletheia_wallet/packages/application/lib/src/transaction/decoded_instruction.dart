import 'package:freezed_annotation/freezed_annotation.dart';

import '../program/program_idl_instruction.dart';
import 'decoded_instruction_account.dart';
import 'decoded_instruction_argument.dart';

part 'decoded_instruction.freezed.dart';

/// A matching definition can still be inspected when its layout is unsupported.
@Freezed(copyWith: false)
sealed class DecodedInstruction with _$DecodedInstruction {
  const factory DecodedInstruction({
    required ProgramIdlInstruction definition,

    /// IDL roles in call order, excluding remaining accounts. Null if ambiguous.
    required List<DecodedInstructionAccount>? accounts,
    // Null means decoding failed. An empty list is a valid zero-argument call.
    required List<DecodedInstructionArgument>? arguments,
  }) = _DecodedInstruction;
}
