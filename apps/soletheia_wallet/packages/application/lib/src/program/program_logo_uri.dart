import 'package:freezed_annotation/freezed_annotation.dart';

part 'program_logo_uri.freezed.dart';

@freezed
sealed class ProgramLogoUri with _$ProgramLogoUri {
  const factory ProgramLogoUri(Uri value) = _ProgramLogoUri;
}
