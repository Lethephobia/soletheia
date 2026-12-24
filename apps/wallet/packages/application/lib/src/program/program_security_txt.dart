import 'package:freezed_annotation/freezed_annotation.dart';

import 'program_description.dart';
import 'program_name.dart';

part 'program_security_txt.freezed.dart';

@freezed
sealed class ProgramSecurityTxt with _$ProgramSecurityTxt {
  const factory ProgramSecurityTxt({
    ProgramName? name,
    ProgramDescription? description,
  }) = _ProgramSecurityTxt;
}
