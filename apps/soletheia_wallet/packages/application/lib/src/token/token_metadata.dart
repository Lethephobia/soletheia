import 'package:freezed_annotation/freezed_annotation.dart';

import 'token_metadata_source.dart';
import 'token_metadata_uri.dart';
import 'token_name.dart';
import 'token_symbol.dart';

part 'token_metadata.freezed.dart';

@freezed
sealed class TokenMetadata with _$TokenMetadata {
  const factory TokenMetadata({
    required TokenMetadataSource source,
    required TokenName name,
    required TokenSymbol symbol,
    TokenMetadataUri? uri,
  }) = _TokenMetadata;
}
