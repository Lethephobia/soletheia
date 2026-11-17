import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_metadata_uri.freezed.dart';

@Freezed(copyWith: false)
sealed class TokenMetadataUri with _$TokenMetadataUri {
  const factory TokenMetadataUri._(Uri value) = _TokenMetadataUri;

  static TokenMetadataUri? tryParse(String text) {
    final uri = Uri.tryParse(text);
    if (uri == null || !uri.hasScheme) return null;
    return TokenMetadataUri._(uri);
  }
}
