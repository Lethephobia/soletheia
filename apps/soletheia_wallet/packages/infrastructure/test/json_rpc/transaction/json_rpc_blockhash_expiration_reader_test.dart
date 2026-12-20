import 'dart:async';
import 'dart:convert';

import 'package:application/json.dart';
import 'package:application/network.dart';
import 'package:application/transaction.dart';
import 'package:fake_async/fake_async.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:infrastructure/rust.dart';
import 'package:infrastructure/src/json_rpc/json_rpc_value_encoder.dart';
import 'package:test/test.dart';

import '../../support/test_json_deserializer.dart';

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  final limit = BlockHeight(BigInt.from(100));
  late http.Client client;
  late Object? height;
  late int calls;
  Completer<void>? pending;

  setUp(() {
    calls = 0;
    height = 99;
    pending = null;
    client = MockClient((request) async {
      calls++;
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['method'], 'getBlockHeight');
      expect(body['params'], [
        {'commitment': 'finalized'},
      ]);
      await pending?.future;
      return http.Response(
        JsonRpcValueEncoder.encode({
          'jsonrpc': '2.0',
          'id': body['id'],
          'result': height,
        }),
        200,
      );
    });
    addTearDown(client.close);
  });

  BlockhashExpirationReader reader({
    JsonDeserializer deserializer = const TestJsonDeserializer(),
  }) {
    return JsonRpcBlockhashExpirationReader(
      client: JsonRpcClient(
        Uri.https('rpc.example'),
        deserializer: deserializer,
        client: client,
        config: const JsonRpcClientConfig(timeout: Duration(seconds: 30)),
      ),
    );
  }

  test(
    'the last valid block height is inclusive and expiration ends polling',
    () {
      fakeAsync((time) {
        final values = <bool>[];
        var done = false;
        reader()
            .watch(lastValidBlockHeight: limit)
            .listen(values.add, onDone: () => done = true);
        time.flushMicrotasks();
        expect(values, [false]);
        height = 100;
        time.elapse(const Duration(seconds: 5));
        expect(values, [false]);
        expect(done, isFalse);
        height = 101;
        time.elapse(const Duration(minutes: 1));
        expect(values, [false, true]);
        expect(done, isTrue);
        expect(calls, 3);
      });
    },
  );

  test('accepts a finalized height across the unsigned 64-bit range', () async {
    final max = (BigInt.one << 64) - BigInt.one;
    height = max;
    final stream = reader(deserializer: const RustJsonDeserializer()).watch(
      lastValidBlockHeight: BlockHeight(max - BigInt.one),
    );
    expect(await stream.single, isTrue);
    expect(calls, 1);
  });

  test(
    'backs off after read errors and reports recovery at the same height',
    () {
      fakeAsync((time) {
        final values = <bool>[];
        final errors = <Object>[];
        final subscription = reader()
            .watch(lastValidBlockHeight: limit)
            .listen(values.add, onError: errors.add);
        time.flushMicrotasks();
        height = 'invalid';
        time.elapse(const Duration(seconds: 5));
        expect(errors.single, isA<BlockhashExpirationReadFailed>());
        height = -1;
        time.elapse(const Duration(seconds: 1));
        expect(
          (errors.last as BlockhashExpirationReadFailed).cause,
          isA<BlockHeightOutOfRange>(),
        );
        height = 99;
        time.elapse(const Duration(seconds: 1));
        expect(calls, 3);
        time.elapse(const Duration(seconds: 1));
        expect(values, [false, false]);
        unawaited(subscription.cancel());
        time.elapse(const Duration(minutes: 1));
        expect(calls, 4);
      });
    },
  );

  test('does not overlap slow requests or continue after cancellation', () {
    fakeAsync((time) {
      pending = Completer<void>();
      final values = <bool>[];
      final subscription = reader()
          .watch(lastValidBlockHeight: limit)
          .listen(values.add);
      time.elapse(const Duration(seconds: 15));
      expect(calls, 1);
      unawaited(subscription.cancel());
      pending!.complete();
      time.elapse(const Duration(minutes: 1));
      expect(calls, 1);
      expect(values, isEmpty);
    });
  });
}
