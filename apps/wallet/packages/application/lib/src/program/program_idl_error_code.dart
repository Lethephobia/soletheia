import 'package:freezed_annotation/freezed_annotation.dart';

import 'program_idl_entry_id.dart';

part 'program_idl_error_code.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramIdlErrorCode with _$ProgramIdlErrorCode {
  const ProgramIdlErrorCode._();

  ProgramIdlEntryId get id => ProgramIdlEntryId.fromError(this);

  const factory ProgramIdlErrorCode({
    required String name,
    required int code,
    String? msg,
    @Default([]) List<String> docs,
  }) = _ProgramIdlErrorCode;
}
