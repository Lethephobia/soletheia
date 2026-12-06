import 'package:freezed_annotation/freezed_annotation.dart';

part 'program_idl_error_code.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramIdlErrorCode with _$ProgramIdlErrorCode {
  const factory ProgramIdlErrorCode({
    required String name,
    required int code,
    String? msg,
    @Default([]) List<String> docs,
  }) = _ProgramIdlErrorCode;
}
