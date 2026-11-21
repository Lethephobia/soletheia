import 'package:freezed_annotation/freezed_annotation.dart';

import 'fiat_price.dart';
import 'price_observation_exception.dart';
import 'price_publish_time.dart';

part 'price_observation.freezed.dart';

/// The price per whole unit and its confidence interval half-width, in the same currency.
@freezed
sealed class PriceObservation with _$PriceObservation {
  factory PriceObservation({
    required FiatPrice price,
    required FiatPrice confidence,
    required PricePublishTime publishedAt,
  }) = _PriceObservation;

  PriceObservation._({required this.price, required this.confidence}) {
    if (price.currency != confidence.currency) {
      throw PriceObservationCurrencyMismatch(
        priceCurrency: price.currency,
        confidenceCurrency: confidence.currency,
      );
    }
  }

  final FiatPrice price;
  final FiatPrice confidence;
}
