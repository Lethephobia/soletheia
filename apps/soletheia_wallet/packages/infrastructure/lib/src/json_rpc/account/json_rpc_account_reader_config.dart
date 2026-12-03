class JsonRpcAccountReaderConfig {
  const JsonRpcAccountReaderConfig({
    this.refreshInterval = const Duration(minutes: 5),
  });
  final Duration refreshInterval;
}
