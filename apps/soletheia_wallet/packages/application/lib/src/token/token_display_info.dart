import 'package:freezed_annotation/freezed_annotation.dart';

import 'token_image_uri.dart';
import 'token_name.dart';
import 'token_symbol.dart';

part 'token_display_info.freezed.dart';

@freezed
sealed class TokenDisplayInfo with _$TokenDisplayInfo {
  const factory TokenDisplayInfo({
    TokenName? name,
    TokenSymbol? symbol,
    TokenImageUri? logoUri,
  }) = _TokenDisplayInfo;
}
