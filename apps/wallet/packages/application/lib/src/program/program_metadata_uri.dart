import 'package:freezed_annotation/freezed_annotation.dart';

part 'program_metadata_uri.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramMetadataUri with _$ProgramMetadataUri {
  const factory ProgramMetadataUri(Uri value) = _ProgramMetadataUri;
}
