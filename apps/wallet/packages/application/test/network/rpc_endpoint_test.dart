import 'package:application/network.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'accepts HTTP endpoints with a host and preserves the path and query',
    () {
      final uri = Uri.parse('http://localhost:8899/rpc?key=test');
      expect(RpcEndpoint.tryParse('  $uri  '), RpcEndpoint(uri));
      expect(RpcEndpoint(uri).value, uri);
    },
  );

  test('enforces the same rules for typed URIs and text input', () {
    for (final text in [
      '',
      '/rpc',
      'https:/rpc',
      'wss://rpc.example',
      'https://rpc.example/#fragment',
    ]) {
      expect(RpcEndpoint.tryParse(text), isNull, reason: text);
      expect(
        () => RpcEndpoint(Uri.parse(text)),
        throwsA(isA<InvalidRpcEndpoint>()),
        reason: text,
      );
    }
    expect(RpcEndpoint.tryParse('https://[broken'), isNull);
  });
}
