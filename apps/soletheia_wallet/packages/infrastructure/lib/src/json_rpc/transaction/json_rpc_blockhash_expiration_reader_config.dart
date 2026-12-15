class JsonRpcBlockhashExpirationReaderConfig {
  const JsonRpcBlockhashExpirationReaderConfig({
    this.refreshInterval = const Duration(seconds: 5),
    this.retryDelays = const [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
      Duration(seconds: 8),
      Duration(seconds: 16),
      Duration(seconds: 30),
    ],
  });

  final Duration refreshInterval;
  final List<Duration> retryDelays;
}
