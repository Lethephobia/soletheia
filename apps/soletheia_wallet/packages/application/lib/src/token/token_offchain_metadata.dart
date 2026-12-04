import 'package:freezed_annotation/freezed_annotation.dart';

import 'token_animation_uri.dart';
import 'token_description.dart';
import 'token_external_uri.dart';
import 'token_image_uri.dart';
import 'token_metadata_attribute.dart';
import 'token_metadata_json.dart';
import 'token_metadata_properties.dart';
import 'token_name.dart';
import 'token_offchain_metadata_extensions.dart';
import 'token_symbol.dart';

part 'token_offchain_metadata.freezed.dart';

@freezed
sealed class TokenOffchainMetadata with _$TokenOffchainMetadata {
  const factory TokenOffchainMetadata({
    required TokenMetadataJson json,
    TokenName? name,
    TokenSymbol? symbol,
    TokenDescription? description,
    TokenImageUri? image,
    TokenAnimationUri? animationUrl,
    TokenExternalUri? externalUrl,
    TokenOffchainMetadataExtensions? extensions,
    @Default([]) List<TokenMetadataAttribute> attributes,
    TokenMetadataProperties? properties,
  }) = _TokenOffchainMetadata;
}
