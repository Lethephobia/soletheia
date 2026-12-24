import 'package:freezed_annotation/freezed_annotation.dart';

import '../json.dart';

part 'program_idl_json.freezed.dart';

/// The original text of a published program IDL document.
@Freezed(copyWith: false)
sealed class ProgramIdlJson with _$ProgramIdlJson {
  const ProgramIdlJson._();

  const factory ProgramIdlJson(String value) = _ProgramIdlJson;

  String format() => JsonFormatter.format(value);
}
