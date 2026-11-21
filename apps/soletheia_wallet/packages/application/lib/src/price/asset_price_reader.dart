import 'asset.dart';
import 'price_observation.dart';

abstract interface class AssetPriceReader {
  /// Watches price snapshots. Assets without a verified feed are omitted.
  /// Observations retain the oracle's publication time even if updates stop.
  Stream<Map<Asset, PriceObservation>> watchMany(Set<Asset> assets);
}
