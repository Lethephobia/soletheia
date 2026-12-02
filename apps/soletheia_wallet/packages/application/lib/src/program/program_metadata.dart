import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'program_description.dart';
import 'program_logo_uri.dart';
import 'program_metadata_uri.dart';
import 'program_name.dart';

part 'program_metadata.freezed.dart';

@freezed
sealed class ProgramMetadata with _$ProgramMetadata {
  const factory ProgramMetadata({
    required AccountAddress address,
    AccountAddress? authority,
    required bool mutable,
    ProgramName? name,
    ProgramLogoUri? logo,
    ProgramDescription? description,
    String? notification,
    ProgramMetadataUri? sdk,
    ProgramMetadataUri? projectUrl,
    @Default([]) List<String> contacts,
    ProgramMetadataUri? policy,
    @Default([]) List<String> preferredLanguages,
    String? encryption,
    ProgramMetadataUri? sourceCode,
    String? sourceRelease,
    String? sourceRevision,
    @Default([]) List<String> auditors,
    String? acknowledgements,
    String? expiry,
    String? version,
  }) = _ProgramMetadata;
}
