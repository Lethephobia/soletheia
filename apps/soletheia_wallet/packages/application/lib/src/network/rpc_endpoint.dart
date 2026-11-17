import 'package:freezed_annotation/freezed_annotation.dart';

import 'rpc_endpoint_exception.dart';

part 'rpc_endpoint.freezed.dart';

@Freezed(copyWith: false)
sealed class RpcEndpoint with _$RpcEndpoint {
  factory RpcEndpoint(Uri value) = _RpcEndpoint;

  RpcEndpoint._(this.value) {
    if (!(value.isScheme('https') || value.isScheme('http')) ||
        value.host.isEmpty ||
        value.hasFragment) {
      throw const InvalidRpcEndpoint();
    }
  }

  final Uri value;

  static RpcEndpoint? tryParse(String text) {
    final uri = Uri.tryParse(text.trim());
    if (uri == null) return null;
    try {
      return RpcEndpoint(uri);
    } on InvalidRpcEndpoint {
      return null;
    }
  }
}
