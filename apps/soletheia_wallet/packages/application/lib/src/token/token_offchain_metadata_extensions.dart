import 'package:freezed_annotation/freezed_annotation.dart';

import 'token_external_uri.dart';

part 'token_offchain_metadata_extensions.freezed.dart';

/// Optional project links supplied by metadata publishers.
@freezed
sealed class TokenOffchainMetadataExtensions
    with _$TokenOffchainMetadataExtensions {
  const factory TokenOffchainMetadataExtensions({
    TokenExternalUri? website,
    TokenExternalUri? twitter,
    TokenExternalUri? telegram,
    TokenExternalUri? tgann,
    TokenExternalUri? tggroup,
    TokenExternalUri? discord,
    TokenExternalUri? github,
  }) = _TokenOffchainMetadataExtensions;
}
