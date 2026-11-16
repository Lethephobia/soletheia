class JsonRpcClientConfig {
  const JsonRpcClientConfig({this.timeout = const Duration(seconds: 10)});
  final Duration timeout;
}
