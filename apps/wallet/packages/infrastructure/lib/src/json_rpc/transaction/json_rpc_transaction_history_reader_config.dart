class JsonRpcTransactionHistoryReaderConfig {
  const JsonRpcTransactionHistoryReaderConfig({
    this.refreshInterval = const Duration(minutes: 1),
  });

  final Duration refreshInterval;
}
