import 'package:application/price.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final publishedAt = PricePublishTime(DateTime.utc(2026, 11, 21));
  final factories = {
    FiatCurrency.usd: FiatPrice.usd,
    FiatCurrency.jpy: FiatPrice.jpy,
    FiatCurrency.eur: FiatPrice.eur,
    FiatCurrency.gbp: FiatPrice.gbp,
    FiatCurrency.chf: FiatPrice.chf,
    FiatCurrency.cad: FiatPrice.cad,
    FiatCurrency.aud: FiatPrice.aud,
  };

  test('accepts price and confidence in each supported currency', () {
    expect(factories.keys, unorderedEquals(FiatCurrency.values));
    for (final entry in factories.entries) {
      final price = entry.value(mantissa: BigInt.from(1250), exponent: -2);
      final confidence = entry.value(mantissa: BigInt.one, exponent: -3);
      expect(price.currency, entry.key);
      final observation = PriceObservation(
        price: price,
        confidence: confidence,
        publishedAt: publishedAt,
      );
      expect(observation.price, price);
      expect(observation.confidence, confidence);
    }
  });

  test('rejects mixed currencies during construction and copying', () {
    final prices = [
      for (final factory in factories.values)
        factory(mantissa: BigInt.one, exponent: -2),
    ];
    expect(prices.toSet(), hasLength(FiatCurrency.values.length));
    for (final price in prices) {
      for (final confidence in prices) {
        if (price.currency == confidence.currency) continue;
        final mismatch = throwsA(
          isA<PriceObservationCurrencyMismatch>()
              .having((e) => e.priceCurrency, 'priceCurrency', price.currency)
              .having(
                (e) => e.confidenceCurrency,
                'confidenceCurrency',
                confidence.currency,
              ),
        );
        expect(() {
          return PriceObservation(
            price: price,
            confidence: confidence,
            publishedAt: publishedAt,
          );
        }, mismatch);
        final observation = PriceObservation(
          price: price,
          confidence: price,
          publishedAt: publishedAt,
        );
        expect(() => observation.copyWith(confidence: confidence), mismatch);
      }
    }
  });
}
