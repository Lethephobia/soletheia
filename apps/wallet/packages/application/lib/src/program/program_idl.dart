import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'program_idl_account.dart';
import 'program_idl_category.dart';
import 'program_idl_entry.dart';
import 'program_idl_entry_id.dart';
import 'program_idl_error_code.dart';
import 'program_idl_event.dart';
import 'program_idl_instruction.dart';
import 'program_idl_json.dart';
import 'program_idl_pda.dart';
import 'program_idl_source.dart';
import 'program_idl_type_def.dart';
import 'program_name.dart';

part 'program_idl.freezed.dart';

/// A published interface. [address] identifies the IDL account itself.
@freezed
sealed class ProgramIdl with _$ProgramIdl {
  const ProgramIdl._();

  Iterable<ProgramIdlInstruction> get allInstructions sync* {
    Iterable<ProgramIdlInstruction> visit(
      List<ProgramIdlInstruction> items,
    ) sync* {
      for (final item in items) {
        yield item;
        if (item is CodamaIdlInstruction) yield* visit(item.subInstructions);
      }
    }

    yield* visit(instructions);
  }

  Iterable<ProgramIdlEntry> entries(ProgramIdlCategory category) {
    return switch (category) {
      ProgramIdlCategory.instructions => allInstructions.map(
        ProgramIdlEntry.instruction,
      ),
      ProgramIdlCategory.accounts => accounts.map(ProgramIdlEntry.account),
      ProgramIdlCategory.types => types.map(ProgramIdlEntry.type),
      ProgramIdlCategory.events => events.map(ProgramIdlEntry.event),
      ProgramIdlCategory.errors => errors.map(ProgramIdlEntry.error),
    };
  }

  ProgramIdlEntry? findEntry(
    ProgramIdlCategory category,
    ProgramIdlEntryId id,
  ) {
    final definitions = entries(category);
    final match = definitions.where((entry) => entry.id == id).firstOrNull;
    if (match != null) return match;

    // Older links and searches stored only the leaf instruction name.
    if (category == ProgramIdlCategory.instructions &&
        !id.value.contains('/')) {
      final name = id.instructionPath.single;
      final candidates = definitions
          .where((entry) => entry.name == name)
          .take(2)
          .toList();
      if (candidates.length == 1) return candidates.single;
    }
    return null;
  }

  const factory ProgramIdl({
    required AccountAddress address,
    required ProgramIdlSource source,
    required AccountAddress? authority,
    required ProgramIdlJson json,
    ProgramName? name,
    String? version,
    @Default([]) List<ProgramIdlInstruction> instructions,
    @Default([]) List<ProgramIdlAccount> accounts,
    @Default({}) Map<String, ProgramIdlPda> pdas,
    @Default([]) List<ProgramIdlTypeDef> types,
    @Default([]) List<ProgramIdlEvent> events,
    @Default([]) List<ProgramIdlErrorCode> errors,
  }) = _ProgramIdl;
}
