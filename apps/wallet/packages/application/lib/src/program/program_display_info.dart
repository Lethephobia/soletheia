import 'package:freezed_annotation/freezed_annotation.dart';

import 'program_description.dart';
import 'program_logo_uri.dart';
import 'program_name.dart';

part 'program_display_info.freezed.dart';

@freezed
sealed class ProgramDisplayInfo with _$ProgramDisplayInfo {
  const factory ProgramDisplayInfo({
    ProgramName? name,
    ProgramDescription? description,
    ProgramLogoUri? logo,
  }) = _ProgramDisplayInfo;
}
