class JsonRpcWebSocketClientConfig {
  const JsonRpcWebSocketClientConfig({
    this.reconnectInterval = const Duration(seconds: 5),
    this.timeout = const Duration(seconds: 10),
    this.pingInterval = const Duration(seconds: 20),
  });

  final Duration reconnectInterval;
  final Duration timeout;
  final Duration pingInterval;
}
