import 'package:freezed_annotation/freezed_annotation.dart';

import 'lamports.dart';
import 'token_holding.dart';

part 'token_portfolio.freezed.dart';

@freezed
sealed class TokenPortfolio with _$TokenPortfolio {
  const factory TokenPortfolio({
    required Lamports lamports,
    required List<TokenHolding> tokens,
  }) = _TokenPortfolio;
}
