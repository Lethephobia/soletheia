import 'package:application/program.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'program_detail_view_state.freezed.dart';

@freezed
abstract class ProgramDetailViewState with _$ProgramDetailViewState {
  const factory ProgramDetailViewState({
    required AsyncValue<ProgramIdl?> idl,
    required AsyncValue<ProgramMetadata?> metadata,
    required ProgramDisplayInfo displayInfo,
  }) = _ProgramDetailViewState;
}
