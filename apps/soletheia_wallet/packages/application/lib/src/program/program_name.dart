import 'package:freezed_annotation/freezed_annotation.dart';

part 'program_name.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramName with _$ProgramName {
  const factory ProgramName(String value) = _ProgramName;
}
