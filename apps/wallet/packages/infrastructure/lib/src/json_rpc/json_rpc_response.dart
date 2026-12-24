import 'json_rpc_exception.dart';
import 'json_rpc_method.dart';

class JsonRpcResponse<T> {
  const JsonRpcResponse(this.result);

  final T result;

  static Object? readResult(Object? response, {required String requestId}) {
    if (response is! Map<String, dynamic> ||
        response['jsonrpc'] != JsonRpcMethod.version ||
        response['id'] != requestId ||
        response.containsKey('result') == response.containsKey('error')) {
      throw const JsonRpcInvalidResponse();
    }
    if (response.containsKey('result')) {
      return response['result'];
    }
    if (response['error'] case {
      'code': final rawCode,
      'message': final String message,
    }) {
      final code = switch (rawCode) {
        final int value => value,
        final BigInt value when value.isValidInt => value.toInt(),
        _ => throw const JsonRpcInvalidResponse(),
      };
      throw JsonRpcServerError(code, message, response['error']['data']);
    }
    throw const JsonRpcInvalidResponse();
  }
}
