import 'package:freezed_annotation/freezed_annotation.dart';

import '../program/program_idl_type.dart';
import 'decoded_instruction_value.dart';

part 'decoded_instruction_argument.freezed.dart';

@Freezed(copyWith: false)
sealed class DecodedInstructionArgument with _$DecodedInstructionArgument {
  const factory DecodedInstructionArgument({
    required String name,
    @Default([]) List<String> docs,
    required ProgramIdlType type,
    required DecodedInstructionValue value,
  }) = _DecodedInstructionArgument;
}
