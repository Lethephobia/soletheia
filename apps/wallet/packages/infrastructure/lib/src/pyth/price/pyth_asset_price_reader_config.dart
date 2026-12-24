class PythAssetPriceReaderConfig {
  const PythAssetPriceReaderConfig({
    this.refreshInterval = const Duration(minutes: 1),
  });

  final Duration refreshInterval;
}
