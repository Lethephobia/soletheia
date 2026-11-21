import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:infrastructure/src/json_rpc/token/get_balance.dart';
import 'package:test/test.dart';

void main() {
  final endpoint = Uri.parse('https://rpc.example');
  test('correlates parallel calls and accepts a null result', () async {
    final ids = <String>{};
    final transport = MockClient((request) async {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final id = body['id'] as String;
      expect(
        id,
        matches(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      );
      expect(ids.add(id), isTrue);
      expect(body['jsonrpc'], '2.0');
      return http.Response(
        jsonEncode({
          'jsonrpc': '2.0',
          'id': id,
          'result': (body['params'] as List).firstOrNull,
        }),
        200,
      );
    });
    addTearDown(transport.close);
    final rpc = JsonRpcClient(endpoint, client: transport);
    final responses = await Future.wait([
      rpc.call(const _Echo('one')),
      rpc.call(const _Echo('two', 2)),
    ]);
    expect(responses.map((response) => response.result), [null, 2]);
  });

  for (final catchesUp in [true, false]) {
    test(
      'preserves minContextSlot across bounded retries (recovers: $catchesUp)',
      () async {
        var attempts = 0;
        final transport = MockClient((request) async {
          attempts++;
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['params'], [
            'owner',
            {'commitment': 'confirmed', 'minContextSlot': 123},
          ]);
          return http.Response(
            jsonEncode({
              'jsonrpc': '2.0',
              'id': body['id'],
              if (catchesUp && attempts == 3)
                'result': {'value': 42}
              else
                'error': {
                  'code': -32016,
                  'message': 'Minimum context slot has not been reached',
                },
            }),
            200,
          );
        });
        addTearDown(transport.close);
        final rpc = JsonRpcClient(
          endpoint,
          client: transport,
          config: const JsonRpcClientConfig(
            minContextSlotRetryDelays: [Duration.zero, Duration.zero],
          ),
        );
        final call = rpc.call(
          const GetBalance(
            'owner',
            commitment: 'confirmed',
            minContextSlot: 123,
          ),
        );
        if (catchesUp) {
          expect((await call).result.value, BigInt.from(42));
        } else {
          await expectLater(
            call,
            throwsA(
              isA<JsonRpcServerError>().having(
                (error) => error.code,
                'code',
                -32016,
              ),
            ),
          );
        }
        expect(attempts, 3);
      },
    );
  }

  test('rejects unrelated responses and preserves server errors', () async {
    var calls = 0;
    final transport = MockClient((request) async {
      calls++;
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final mismatch = body['method'] == 'mismatch';
      return http.Response(
        jsonEncode({
          'jsonrpc': '2.0',
          'id': mismatch ? 'c118e961-013b-4410-ac48-a0ce86a40712' : body['id'],
          'error': {'code': -32000, 'message': 'unavailable', 'data': 42},
        }),
        200,
      );
    });
    addTearDown(transport.close);
    final rpc = JsonRpcClient(endpoint, client: transport);
    await expectLater(
      rpc.call(const _Echo('mismatch')),
      throwsA(isA<JsonRpcInvalidResponse>()),
    );
    await expectLater(
      rpc.call(const _Echo('fail')),
      throwsA(
        isA<JsonRpcServerError>()
            .having((e) => e.code, 'code', -32000)
            .having((e) => e.message, 'message', 'unavailable')
            .having((e) => e.data, 'data', 42),
      ),
    );
    expect(calls, 2);
  });
}

class _Echo extends JsonRpcMethod<int?> {
  const _Echo(super.method, [this.argument]);

  final int? argument;

  @override
  List<Object?> get params => [?argument];

  @override
  int? decodeResult(Object? json) => json as int?;
}
