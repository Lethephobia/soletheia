import 'package:freezed_annotation/freezed_annotation.dart';

part 'program_description.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramDescription with _$ProgramDescription {
  const factory ProgramDescription(String value) = _ProgramDescription;
}
