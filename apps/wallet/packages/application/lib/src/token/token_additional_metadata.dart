import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_additional_metadata.freezed.dart';

/// The key-value pairs published in SPL Token Metadata's `additional_metadata`.
@Freezed(copyWith: false)
final class TokenAdditionalMetadata with _$TokenAdditionalMetadata {
  TokenAdditionalMetadata(Map<String, String> value)
    : value = Map.unmodifiable(value);

  const TokenAdditionalMetadata.empty() : value = const {};

  final Map<String, String> value;
}
