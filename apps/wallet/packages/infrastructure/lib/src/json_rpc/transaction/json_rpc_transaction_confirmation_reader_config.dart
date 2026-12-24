class JsonRpcTransactionConfirmationReaderConfig {
  const JsonRpcTransactionConfirmationReaderConfig({
    this.refreshInterval = const Duration(seconds: 5),
  });

  final Duration refreshInterval;
}
