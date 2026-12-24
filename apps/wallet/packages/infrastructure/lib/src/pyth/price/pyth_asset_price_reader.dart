import 'package:application/network.dart';
import 'package:application/price.dart';

import '../../json_rpc/account_slot_subscription.dart';
import '../../json_rpc/json_rpc_client.dart';
import '../../json_rpc/json_rpc_watch.dart';
import '../../json_rpc/json_rpc_web_socket_client.dart';
import 'pyth_asset_price_reader_config.dart';
import 'pyth_price_feed.dart';

class PythAssetPriceReader implements AssetPriceReader {
  const PythAssetPriceReader({
    required this.cluster,
    required this.client,
    required this.webSocketClient,
    this.config = const PythAssetPriceReaderConfig(),
  });

  final Cluster cluster;
  final JsonRpcClient client;
  final JsonRpcWebSocketClient webSocketClient;
  final PythAssetPriceReaderConfig config;
  static const _commitment = 'confirmed';

  @override
  Stream<Map<Asset, PriceObservation>> watchMany(Set<Asset> assets) {
    if (cluster != Cluster.mainnet) return Stream.value(const {});
    final feeds = {
      for (final entry in PythPriceFeed.mainnet.entries)
        if (assets.contains(entry.key)) entry.key: entry.value,
    };
    if (feeds.isEmpty) return Stream.value(const {});

    final addresses = [for (final feed in feeds.values) feed.address];
    final events = webSocketClient.subscribe({
      for (final feed in feeds.values)
        feed.address: AccountSlotSubscription.account(
          feed.address,
          commitment: _commitment,
        ),
    });
    final latest = <Asset, PriceObservation>{};
    var minSlot = 0;
    var cancelled = false;
    return JsonRpcWatch<Map<Asset, PriceObservation>>(
      refreshInterval: config.refreshInterval,
    ).watch(
      events: events,
      onCancel: () => cancelled = true,
      onNotification: (_, slot) {
        if (slot > minSlot) minSlot = slot;
      },
      read: ({required refreshAll}) async {
        try {
          final records = await client.accounts.read(
            addresses,
            minContextSlot: minSlot,
            commitment: _commitment,
            isCancelled: () => cancelled,
          );
          if (records.slot > minSlot) minSlot = records.slot;
          final snapshot = <Asset, PriceObservation>{};
          for (final entry in feeds.entries) {
            final raw = records.accounts[entry.value.address];
            if (raw == null) continue;
            final observation = entry.value.decode(raw);
            if (observation == null) continue;
            final previous = latest[entry.key];
            final current =
                previous != null &&
                    previous.publishedAt.isAfter(observation.publishedAt)
                ? previous
                : observation;
            latest[entry.key] = current;
            snapshot[entry.key] = current;
          }
          return Map.unmodifiable(snapshot);
        } on Exception catch (error) {
          throw AssetPriceReadFailed(error);
        }
      },
    );
  }
}
