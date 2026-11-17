class JsonRpcTokenMetadataReaderConfig {
  const JsonRpcTokenMetadataReaderConfig({
    this.refreshInterval = const Duration(minutes: 5),
  });
  final Duration refreshInterval;
}
