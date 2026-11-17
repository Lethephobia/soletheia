import 'package:freezed_annotation/freezed_annotation.dart';

import 'mint_balance.dart';
import 'token_metadata.dart';

part 'token_holding.freezed.dart';

@freezed
sealed class TokenHolding with _$TokenHolding {
  const factory TokenHolding({
    required MintBalance balance,
    TokenMetadata? metadata,
  }) = _TokenHolding;
}
