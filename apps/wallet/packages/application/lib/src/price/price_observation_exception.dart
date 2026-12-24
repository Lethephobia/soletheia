import 'fiat_currency.dart';

sealed class PriceObservationException implements Exception {
  const PriceObservationException();
}

final class PriceObservationCurrencyMismatch extends PriceObservationException {
  const PriceObservationCurrencyMismatch({
    required this.priceCurrency,
    required this.confidenceCurrency,
  });

  final FiatCurrency priceCurrency;
  final FiatCurrency confidenceCurrency;
}
