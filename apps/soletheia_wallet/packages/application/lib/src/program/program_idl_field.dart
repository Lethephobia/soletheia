import 'package:freezed_annotation/freezed_annotation.dart';

import 'program_idl_type.dart';
import 'program_idl_value.dart';

part 'program_idl_field.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramIdlField with _$ProgramIdlField {
  const factory ProgramIdlField({
    required String name,
    required ProgramIdlType type,
    @Default([]) List<String> docs,
    bool? index,
    ProgramIdlValue? defaultValue,
    String? defaultValueStrategy,
  }) = _ProgramIdlField;
}
