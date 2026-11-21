import 'package:freezed_annotation/freezed_annotation.dart';

import 'fiat_currency.dart';

part 'fiat_price.freezed.dart';

/// A price equal to the mantissa multiplied by ten to the exponent, in [currency].
@Freezed(copyWith: false)
sealed class FiatPrice with _$FiatPrice {
  const FiatPrice._();

  const factory FiatPrice.usd({
    required BigInt mantissa,
    required int exponent,
  }) = UsdPrice;

  const factory FiatPrice.jpy({
    required BigInt mantissa,
    required int exponent,
  }) = JpyPrice;

  const factory FiatPrice.eur({
    required BigInt mantissa,
    required int exponent,
  }) = EurPrice;

  const factory FiatPrice.gbp({
    required BigInt mantissa,
    required int exponent,
  }) = GbpPrice;

  const factory FiatPrice.chf({
    required BigInt mantissa,
    required int exponent,
  }) = ChfPrice;

  const factory FiatPrice.cad({
    required BigInt mantissa,
    required int exponent,
  }) = CadPrice;

  const factory FiatPrice.aud({
    required BigInt mantissa,
    required int exponent,
  }) = AudPrice;

  FiatCurrency get currency {
    return switch (this) {
      UsdPrice() => FiatCurrency.usd,
      JpyPrice() => FiatCurrency.jpy,
      EurPrice() => FiatCurrency.eur,
      GbpPrice() => FiatCurrency.gbp,
      ChfPrice() => FiatCurrency.chf,
      CadPrice() => FiatCurrency.cad,
      AudPrice() => FiatCurrency.aud,
    };
  }
}
