import 'json_rpc_exception.dart';
import 'json_rpc_method.dart';

abstract class JsonRpcSubscription<TNotification> extends JsonRpcMethod<int> {
  const JsonRpcSubscription(super.method);

  @override
  int decodeResult(Object? json) {
    if (json is int) return json;
    throw const JsonRpcInvalidResponse();
  }

  TNotification decodeNotification(Object? json);
}
