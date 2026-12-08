import 'package:application/program.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'program_detail_view_state.freezed.dart';

@freezed
abstract class ProgramDetailViewState with _$ProgramDetailViewState {
  const ProgramDetailViewState._();

  const factory ProgramDetailViewState({
    required AsyncValue<ProgramIdl?> idl,
    required AsyncValue<ProgramMetadata?> metadata,
    required ProgramDisplayInfo displayInfo,
  }) = _ProgramDetailViewState;

  String? get referenceProgramName {
    final name = displayInfo.name?.value.trim();
    if (name != null && name.isNotEmpty) return name;
    final idlName = idl.value?.name?.value.trim();
    return idlName == null || idlName.isEmpty ? null : idlName;
  }
}
