import 'package:freezed_annotation/freezed_annotation.dart';

import 'program_idl_account.dart';
import 'program_idl_category.dart';
import 'program_idl_entry_id.dart';
import 'program_idl_error_code.dart';
import 'program_idl_event.dart';
import 'program_idl_instruction.dart';
import 'program_idl_type_def.dart';

part 'program_idl_entry.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramIdlEntry with _$ProgramIdlEntry {
  const ProgramIdlEntry._();

  const factory ProgramIdlEntry.instruction(ProgramIdlInstruction value) =
      IdlInstructionEntry;

  const factory ProgramIdlEntry.account(ProgramIdlAccount value) =
      IdlAccountEntry;

  const factory ProgramIdlEntry.type(ProgramIdlTypeDef value) = IdlTypeEntry;

  const factory ProgramIdlEntry.event(ProgramIdlEvent value) = IdlEventEntry;

  const factory ProgramIdlEntry.error(ProgramIdlErrorCode value) =
      IdlErrorEntry;

  ProgramIdlCategory get category {
    return switch (this) {
      IdlInstructionEntry() => ProgramIdlCategory.instructions,
      IdlAccountEntry() => ProgramIdlCategory.accounts,
      IdlTypeEntry() => ProgramIdlCategory.types,
      IdlEventEntry() => ProgramIdlCategory.events,
      IdlErrorEntry() => ProgramIdlCategory.errors,
    };
  }

  ProgramIdlEntryId get id {
    return switch (this) {
      IdlInstructionEntry(:final value) => value.id,
      IdlAccountEntry(:final value) => value.id,
      IdlTypeEntry(:final value) => value.id,
      IdlEventEntry(:final value) => value.id,
      IdlErrorEntry(:final value) => value.id,
    };
  }

  String get name {
    return switch (this) {
      IdlInstructionEntry(:final value) => value.name,
      IdlAccountEntry(:final value) => value.name,
      IdlTypeEntry(:final value) => value.name,
      IdlEventEntry(:final value) => value.name,
      IdlErrorEntry(:final value) => value.name,
    };
  }

  List<String> get docs {
    return switch (this) {
      IdlInstructionEntry(:final value) => value.docs,
      IdlAccountEntry(:final value) => value.docs,
      IdlTypeEntry(:final value) => value.docs,
      IdlEventEntry(:final value) => value.docs,
      IdlErrorEntry(:final value) => value.docs,
    };
  }
}
