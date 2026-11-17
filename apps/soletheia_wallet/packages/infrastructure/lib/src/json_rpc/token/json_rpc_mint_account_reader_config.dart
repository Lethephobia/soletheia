class JsonRpcMintAccountReaderConfig {
  const JsonRpcMintAccountReaderConfig({
    this.refreshInterval = const Duration(minutes: 5),
  });
  final Duration refreshInterval;
}
