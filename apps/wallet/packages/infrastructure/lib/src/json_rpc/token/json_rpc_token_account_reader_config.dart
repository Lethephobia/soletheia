class JsonRpcTokenAccountReaderConfig {
  const JsonRpcTokenAccountReaderConfig({
    this.refreshInterval = const Duration(minutes: 1),
  });

  final Duration refreshInterval;
}
