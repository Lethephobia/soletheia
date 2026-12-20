import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:infrastructure/src/json_rpc/token/get_balance.dart';
import 'package:test/test.dart';

import '../support/test_json_deserializer.dart';

void main() {
  final endpoint = Uri.parse('https://rpc.example');
  final rateLimited = throwsA(
    isA<JsonRpcHttpError>().having(
      (error) => error.statusCode,
      'statusCode',
      429,
    ),
  );

  test('shares Retry-After across methods but not other RPC clients', () {
    fakeAsync((time) {
      final calls = <String>[];
      final transport = MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        calls.add(body['method'] as String);
        if (calls.length == 1) {
          return http.Response('', 429, headers: {'Retry-After': '10'});
        }
        return http.Response(
          jsonEncode({'jsonrpc': '2.0', 'id': body['id'], 'result': 42}),
          200,
        );
      });
      addTearDown(transport.close);
      final rpc = JsonRpcClient(
        endpoint,
        deserializer: const TestJsonDeserializer(),
        client: transport,
      );
      final other = JsonRpcClient(
        Uri.parse('https://other.example'),
        deserializer: const TestJsonDeserializer(),
        client: transport,
      );
      unawaited(expectLater(rpc.call(const _Echo('first')), rateLimited));
      time.flushMicrotasks();
      unawaited(expectLater(rpc.call(const _Echo('second')), completes));
      unawaited(expectLater(other.call(const _Echo('other')), completes));
      time.elapse(const Duration(seconds: 7));
      unawaited(expectLater(rpc.call(const _Echo('third')), completes));
      time.elapse(const Duration(milliseconds: 2999));
      expect(calls, ['first', 'other']);
      time.elapse(const Duration(milliseconds: 1));
      expect(calls, ['first', 'other', 'second', 'third']);
    });
  });

  test('overlapping 429s can extend but never shorten an existing wait', () {
    final start = DateTime.utc(2026, 1, 1);
    fakeAsync((time) {
      var calls = 0;
      final later = Completer<http.Response>();
      final shorter = Completer<http.Response>();
      final transport = MockClient((request) async {
        return switch (++calls) {
          1 => http.Response('', 429, headers: {'retry-after': '2'}),
          2 => later.future,
          3 => shorter.future,
          _ => http.Response('', 429),
        };
      });
      addTearDown(transport.close);
      final rpc = JsonRpcClient(
        endpoint,
        deserializer: const TestJsonDeserializer(),
        client: transport,
      );
      for (var i = 0; i < 3; i++) {
        unawaited(expectLater(rpc.call(const _Echo('parallel')), rateLimited));
      }
      time.flushMicrotasks();
      expect(calls, 3);
      unawaited(expectLater(rpc.call(const _Echo('waiting')), rateLimited));
      time.elapse(const Duration(seconds: 1));
      later.complete(
        http.Response(
          '',
          429,
          headers: {
            'retry-after': HttpDate.format(
              start.add(const Duration(seconds: 6)),
            ),
          },
        ),
      );
      time.flushMicrotasks();
      shorter.complete(http.Response('', 429, headers: {'retry-after': '2'}));
      time.elapse(const Duration(seconds: 4));
      expect(calls, 3);
      time.elapse(const Duration(seconds: 1));
      expect(calls, 4);
    }, initialTime: start);
  });

  test(
    'invalid, absent or expired Retry-After leaves retries to the caller',
    () {
      fakeAsync((time) {
        final values = [
          null,
          'invalid',
          '-2',
          '0',
          'Sun, 06 Nov 1994 08:49:37 GMT',
        ];
        var calls = 0;
        final transport = MockClient((request) async {
          final value = values[calls++];
          return http.Response('', 429, headers: {'retry-after': ?value});
        });
        addTearDown(transport.close);
        final rpc = JsonRpcClient(
          endpoint,
          deserializer: const TestJsonDeserializer(),
          client: transport,
        );
        for (var i = 0; i < values.length; i++) {
          unawaited(expectLater(rpc.call(const _Echo('read')), rateLimited));
          time.flushMicrotasks();
          expect(calls, i + 1);
        }
      }, initialTime: DateTime.utc(2026));
    },
  );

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
    final rpc = JsonRpcClient(
      endpoint,
      deserializer: const TestJsonDeserializer(),
      client: transport,
    );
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
                'result': {
                  'context': {'slot': 123},
                  'value': 42,
                }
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
          deserializer: const TestJsonDeserializer(),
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
          expect((await call).result.balance.value, BigInt.from(42));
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
    final rpc = JsonRpcClient(
      endpoint,
      deserializer: const TestJsonDeserializer(),
      client: transport,
    );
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
