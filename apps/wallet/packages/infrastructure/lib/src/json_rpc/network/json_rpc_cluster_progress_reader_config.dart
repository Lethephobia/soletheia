class JsonRpcClusterProgressReaderConfig {
  const JsonRpcClusterProgressReaderConfig({
    this.refreshInterval = const Duration(seconds: 30),
    this.leaderWindowSize = 128,
  }) : assert(leaderWindowSize >= 1 && leaderWindowSize <= 5000);

  final Duration refreshInterval;
  final int leaderWindowSize;
}
