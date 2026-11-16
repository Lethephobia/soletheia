abstract class JsonRpcMethod<T> {
  const JsonRpcMethod(this.method);

  final String method;
  List<Object?> get params => const [];
  static const version = '2.0';

  T decodeResult(Object? json);

  Map<String, Object?> toJson(String id) {
    return {'jsonrpc': version, 'id': id, 'method': method, 'params': params};
  }
}
