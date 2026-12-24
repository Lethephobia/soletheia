import 'dart:async';
import 'dart:convert';

import 'package:fake_async/fake_async.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:test/test.dart';

import '../support/test_json_deserializer.dart';

void main() {
  final endpoint = Uri.https('rpc.example');

  test(
    'a stale batch response cannot be relabeled with the requested slot',
    () async {
      var slot = 100;
      final transport = MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'jsonrpc': '2.0',
            'id': body['id'],
            'result': {
              'context': {'slot': slot},
              'value': [null],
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
      );
      final batch = rpc.accounts;
      await expectLater(
        batch.read(['a'], commitment: 'confirmed', minContextSlot: 110),
        throwsA(isA<JsonRpcInvalidResponse>()),
      );
      slot = 115;
      final result = await batch.read(
        ['a'],
        commitment: 'confirmed',
        minContextSlot: 110,
      );
      expect(result.slot, 115);
    },
  );

  for (final keepListener in [true, false]) {
    test(
      'prunes cancelled keys and slot constraints after a cooldown (active: $keepListener)',
      () {
        fakeAsync((time) {
          var calls = 0;
          final transport = MockClient((request) async {
            calls++;
            if (calls == 1) {
              return http.Response('', 429, headers: {'Retry-After': '2'});
            }
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            expect(body['params'][0], ['a']);
            expect(body['params'][1]['minContextSlot'], 12);
            return http.Response(
              jsonEncode({
                'jsonrpc': '2.0',
                'id': body['id'],
                'result': {
                  'context': {'slot': 12},
                  'value': [null],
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
          );
          unawaited(
            expectLater(
              rpc.accounts.read(
                ['a'],
                commitment: 'confirmed',
                minContextSlot: 0,
              ),
              throwsA(isA<JsonRpcHttpError>()),
            ),
          );
          time.elapse(Duration.zero);
          var cancelled = false;
          final pending = rpc.accounts.read(
            ['a', 'b'],
            commitment: 'confirmed',
            minContextSlot: 500,
            isCancelled: () => cancelled,
          );
          unawaited(
            expectLater(pending, throwsA(isA<JsonRpcRequestCancelled>())),
          );
          if (keepListener) {
            unawaited(
              expectLater(
                rpc.accounts.read(
                  ['a'],
                  commitment: 'confirmed',
                  minContextSlot: 12,
                ),
                completes,
              ),
            );
          }
          time.elapse(const Duration(seconds: 1));
          expect(calls, 1);
          cancelled = true;
          time.elapse(const Duration(seconds: 1));
          expect(calls, keepListener ? 2 : 1);
        });
      },
    );
  }
}
