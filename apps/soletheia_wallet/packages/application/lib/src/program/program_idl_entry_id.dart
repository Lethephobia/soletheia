import 'package:freezed_annotation/freezed_annotation.dart';

import 'program_idl_account.dart';
import 'program_idl_error_code.dart';
import 'program_idl_event.dart';
import 'program_idl_instruction.dart';
import 'program_idl_type_def.dart';

part 'program_idl_entry_id.freezed.dart';

/// Identifies a definition within its category in a single IDL.
@Freezed(copyWith: false)
sealed class ProgramIdlEntryId with _$ProgramIdlEntryId {
  const ProgramIdlEntryId._();

  const factory ProgramIdlEntryId(String value) = _ProgramIdlEntryId;

  factory ProgramIdlEntryId.fromInstruction(ProgramIdlInstruction instruction) {
    return ProgramIdlEntryId.fromInstructionPath([
      if (instruction is CodamaIdlInstruction) ...instruction.parents,
      instruction.name,
    ]);
  }

  // Escape each segment so a name containing "/" cannot match a nested path.
  factory ProgramIdlEntryId.fromInstructionPath(List<String> path) {
    return ProgramIdlEntryId(path.map(Uri.encodeComponent).join('/'));
  }

  factory ProgramIdlEntryId.fromAccount(ProgramIdlAccount account) {
    return ProgramIdlEntryId(account.name);
  }

  factory ProgramIdlEntryId.fromType(ProgramIdlTypeDef type) {
    return ProgramIdlEntryId(type.name);
  }

  factory ProgramIdlEntryId.fromEvent(ProgramIdlEvent event) {
    return ProgramIdlEntryId(event.name);
  }

  factory ProgramIdlEntryId.fromError(ProgramIdlErrorCode error) {
    return ProgramIdlEntryId(error.code.toString());
  }

  List<String> get instructionPath {
    return value.split('/').map(Uri.decodeComponent).toList();
  }
}
