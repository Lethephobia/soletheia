class JsonRpcTokenBalanceReaderConfig {
  const JsonRpcTokenBalanceReaderConfig({
    this.refreshInterval = const Duration(minutes: 1),
  });

  final Duration refreshInterval;
}
