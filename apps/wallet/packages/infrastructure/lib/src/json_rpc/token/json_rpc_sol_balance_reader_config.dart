class JsonRpcSolBalanceReaderConfig {
  const JsonRpcSolBalanceReaderConfig({
    this.refreshInterval = const Duration(minutes: 1),
  });

  final Duration refreshInterval;
}
