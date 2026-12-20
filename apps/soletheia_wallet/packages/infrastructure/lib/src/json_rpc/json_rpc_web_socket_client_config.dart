class JsonRpcWebSocketClientConfig {
  const JsonRpcWebSocketClientConfig({
    this.reconnectInterval = const Duration(seconds: 5),
    this.maxReconnectInterval = const Duration(minutes: 1),
    this.handoverTimeout = const Duration(milliseconds: 250),
    this.timeout = const Duration(seconds: 10),
    this.pingInterval = const Duration(seconds: 20),
  });

  final Duration reconnectInterval;
  final Duration maxReconnectInterval;
  final Duration handoverTimeout;
  final Duration timeout;
  final Duration pingInterval;
}
