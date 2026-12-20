sealed class JsonRpcException implements Exception {
  const JsonRpcException();
}

final class JsonRpcInvalidResponse extends JsonRpcException {
  const JsonRpcInvalidResponse();
}

final class JsonRpcServerError extends JsonRpcException {
  const JsonRpcServerError(this.code, this.message, this.data);

  static const minContextSlotNotReached = -32016;

  final int code;
  final String message;
  final Object? data;
}

final class JsonRpcHttpError extends JsonRpcException {
  const JsonRpcHttpError(this.statusCode);

  final int statusCode;
}

final class JsonRpcRequestCancelled extends JsonRpcException {
  const JsonRpcRequestCancelled();
}
