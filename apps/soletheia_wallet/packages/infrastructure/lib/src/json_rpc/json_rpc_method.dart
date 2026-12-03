import 'dart:convert';

abstract class JsonRpcMethod<T> {
  const JsonRpcMethod(this.method);

  final String method;
  List<Object?> get params => const [];
  Map<String, Object?>? get namedParams => null;
  static const version = '2.0';

  Object? decodeEnvelope(String source) => jsonDecode(source);

  T decodeResult(Object? json);

  Map<String, Object?> toJson(String id) {
    return {
      'jsonrpc': version,
      'id': id,
      'method': method,
      'params': namedParams ?? params,
    };
  }
}
