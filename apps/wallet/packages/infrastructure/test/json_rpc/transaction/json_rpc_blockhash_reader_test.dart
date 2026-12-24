import 'dart:convert';
import 'dart:typed_data';

import 'package:application/network.dart';
import 'package:application/transaction.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:infrastructure/rust.dart';
import 'package:infrastructure/src/json_rpc/json_rpc_value_encoder.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  final endpoint = Uri.parse('https://example.test');
  final hash = Blockhash(Uint8List(32)..last = 1);
  late BlockhashReader reader;
  late Map<String, Object?> context;
  late Map<String, Object?> value;
  late Map<String, Object?> response;
  late int status;

  setUp(() {
    context = {'slot': 1234, 'apiVersion': '3.0.0'};
    value = {'blockhash': hash.toBase58(), 'lastValidBlockHeight': 999};
    response = {
      'result': {'context': context, 'value': value},
    };
    status = 200;
    final client = MockClient((request) async {
      expect(request.url, endpoint);
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['method'], 'getLatestBlockhash');
      expect(body['params'], [
        {'commitment': 'confirmed'},
      ]);
      return http.Response(
        JsonRpcValueEncoder.encode({
          'jsonrpc': '2.0',
          'id': body['id'],
          ...response,
        }),
        status,
      );
    });
    addTearDown(client.close);
    reader = JsonRpcBlockhashReader(
      client: JsonRpcClient(
        endpoint,
        deserializer: const RustJsonDeserializer(),
        client: client,
      ),
    );
  });

  test('fetches a fresh blockhash, expiry and context together', () async {
    expect(
      await reader.fetchLatest(),
      LatestBlockhash(
        blockhash: hash,
        lastValidBlockHeight: BlockHeight(BigInt.from(999)),
        contextSlot: Slot(1234),
      ),
    );

    final next = Blockhash(Uint8List(32)..first = 255);
    final maxHeight = (BigInt.one << 64) - BigInt.one;
    context['slot'] = 1235;
    value['blockhash'] = next.toBase58();
    value['lastValidBlockHeight'] = maxHeight;
    expect(
      await reader.fetchLatest(),
      LatestBlockhash(
        blockhash: next,
        lastValidBlockHeight: BlockHeight(maxHeight),
        contextSlot: Slot(1235),
      ),
    );
  });

  test('rejects malformed blockhashes', () async {
    for (final invalid in ['0', '1' * 31, '1' * 33]) {
      value['blockhash'] = invalid;
      await expectLater(
        reader.fetchLatest(),
        throwsA(
          isA<BlockhashReadFailed>().having(
            (error) => error.cause,
            'cause',
            isA<BlockhashException>(),
          ),
        ),
      );
    }
  });

  test('rejects missing or out-of-range slots and block heights', () async {
    for (final invalid in [null, '123', -1, BigInt.one << 63]) {
      context['slot'] = invalid;
      await expectLater(
        reader.fetchLatest(),
        throwsA(isA<BlockhashReadFailed>()),
      );
    }
    context['slot'] = 1234;
    for (final invalid in [null, '999', -1, BigInt.one << 64]) {
      value['lastValidBlockHeight'] = invalid;
      await expectLater(
        reader.fetchLatest(),
        throwsA(isA<BlockhashReadFailed>()),
      );
    }
  });

  test('preserves RPC and HTTP errors as the cause', () async {
    response = {
      'error': {'code': -32005, 'message': 'Node is unhealthy'},
    };
    await expectLater(
      reader.fetchLatest(),
      throwsA(
        isA<BlockhashReadFailed>().having(
          (error) => error.cause,
          'cause',
          isA<JsonRpcServerError>(),
        ),
      ),
    );
    status = 503;
    await expectLater(
      reader.fetchLatest(),
      throwsA(
        isA<BlockhashReadFailed>().having(
          (error) => error.cause,
          'cause',
          isA<JsonRpcHttpError>(),
        ),
      ),
    );
  });
}
