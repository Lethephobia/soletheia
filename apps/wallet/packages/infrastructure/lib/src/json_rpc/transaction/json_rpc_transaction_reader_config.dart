class JsonRpcTransactionReaderConfig {
  const JsonRpcTransactionReaderConfig({
    this.notFoundRetryDelays = const [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
      Duration(seconds: 8),
      Duration(seconds: 16),
      Duration(seconds: 30),
    ],
  });

  final List<Duration> notFoundRetryDelays;
}
