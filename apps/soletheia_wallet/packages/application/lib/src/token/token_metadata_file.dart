import 'package:freezed_annotation/freezed_annotation.dart';

import 'token_file_mime_type.dart';
import 'token_file_uri.dart';

part 'token_metadata_file.freezed.dart';

@freezed
sealed class TokenMetadataFile with _$TokenMetadataFile {
  const factory TokenMetadataFile({
    required TokenFileUri uri,
    required TokenFileMimeType type,
    bool? cdn,
  }) = _TokenMetadataFile;
}
