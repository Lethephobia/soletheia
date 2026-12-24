class JsonRpcClientConfig {
  const JsonRpcClientConfig({
    this.timeout = const Duration(seconds: 10),
    this.minContextSlotRetryDelays = const [
      Duration(milliseconds: 400),
      Duration(milliseconds: 800),
      Duration(milliseconds: 1600),
    ],
  });

  final Duration timeout;
  final List<Duration> minContextSlotRetryDelays;
}
