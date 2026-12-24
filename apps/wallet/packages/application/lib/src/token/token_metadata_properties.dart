import 'package:freezed_annotation/freezed_annotation.dart';

import 'token_media_category.dart';
import 'token_metadata_file.dart';

part 'token_metadata_properties.freezed.dart';

@freezed
sealed class TokenMetadataProperties with _$TokenMetadataProperties {
  const factory TokenMetadataProperties({
    TokenMediaCategory? category,
    @Default([]) List<TokenMetadataFile> files,
  }) = _TokenMetadataProperties;
}
