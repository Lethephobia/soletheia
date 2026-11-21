import 'package:freezed_annotation/freezed_annotation.dart';

import 'token_image_uri.dart';
import 'token_name.dart';
import 'token_symbol.dart';

part 'token_registry_entry.freezed.dart';

@freezed
sealed class TokenRegistryEntry with _$TokenRegistryEntry {
  const factory TokenRegistryEntry({
    required TokenName name,
    required TokenSymbol symbol,
    TokenImageUri? logoUri,
  }) = _TokenRegistryEntry;
}
