import 'package:freezed_annotation/freezed_annotation.dart';

import 'program_idl_entry_id.dart';
import 'program_idl_repr.dart';
import 'program_idl_type.dart';
import 'program_idl_type_def_generic.dart';

part 'program_idl_type_def.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramIdlTypeDef with _$ProgramIdlTypeDef {
  const ProgramIdlTypeDef._();

  ProgramIdlEntryId get id => ProgramIdlEntryId.fromType(this);

  const factory ProgramIdlTypeDef({
    required String name,
    required ProgramIdlType type,
    @Default([]) List<String> docs,
    @Default([]) List<ProgramIdlTypeDefGeneric> generics,
    String? serialization,
    ProgramIdlRepr? repr,
  }) = _ProgramIdlTypeDef;
}
