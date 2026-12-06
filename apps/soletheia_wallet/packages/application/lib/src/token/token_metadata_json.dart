import 'package:freezed_annotation/freezed_annotation.dart';

import '../json.dart';

part 'token_metadata_json.freezed.dart';

/// The original text of a decoded token metadata document.
@Freezed(copyWith: false)
sealed class TokenMetadataJson with _$TokenMetadataJson {
  const TokenMetadataJson._();

  const factory TokenMetadataJson(String value) = _TokenMetadataJson;

  String format() => JsonFormatter.format(value);
}
