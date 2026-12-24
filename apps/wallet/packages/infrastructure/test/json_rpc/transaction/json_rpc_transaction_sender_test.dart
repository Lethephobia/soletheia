import 'dart:convert';
import 'dart:typed_data';

import 'package:application/network.dart';
import 'package:application/transaction.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:infrastructure/rust.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  final endpoint = Uri.https('rpc.example');
  final signature = TransactionSignature(Uint8List(64)..last = 255);
  final transaction = SignedTransaction(
    Uint8List.fromList([0x81, 1, ...Uint8List(1300), ...signature.bytes]),
  );
  final minContextSlot = Slot(120);
  late TransactionSender sender;
  late int attempts;
  late Map<String, Object?> response;
  late int status;
  late bool failConnection;
  late bool staleSlot;

  setUp(() {
    attempts = 0;
    response = {'result': signature.toBase58()};
    status = 200;
    failConnection = false;
    staleSlot = false;
    final client = MockClient((request) async {
      attempts++;
      expect(request.url, endpoint);
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['method'], 'sendTransaction');
      expect(body['params'], [
        base64Encode(transaction.bytes),
        {
          'encoding': 'base64',
          'skipPreflight': false,
          'preflightCommitment': 'confirmed',
          'minContextSlot': minContextSlot.value,
        },
      ]);
      if (failConnection) {
        throw http.ClientException('Connection closed');
      }
      return http.Response(
        jsonEncode({
          'jsonrpc': '2.0',
          'id': body['id'],
          if (staleSlot && attempts == 1)
            'error': {
              'code': JsonRpcServerError.minContextSlotNotReached,
              'message': 'Minimum context slot has not been reached',
            }
          else
            ...response,
        }),
        status,
      );
    });
    addTearDown(client.close);
    sender = JsonRpcTransactionSender(
      client: JsonRpcClient(
        endpoint,
        deserializer: const RustJsonDeserializer(),
        client: client,
        config: const JsonRpcClientConfig(
          minContextSlotRetryDelays: [Duration.zero],
        ),
      ),
    );
  });

  Future<TransactionSignature> send() {
    return sender.send(transaction, minContextSlot: minContextSlot);
  }

  test('submits the signed bytes once and returns the RPC signature', () async {
    expect(await send(), signature);
    expect(attempts, 1);
  });

  test('uses the client retry policy when the node is behind', () async {
    staleSlot = true;
    expect(await send(), signature);
    expect(attempts, 2);
  });

  test('decodes instruction errors from preflight failures', () async {
    response = {
      'error': {
        'code': -32002,
        'message': 'Transaction simulation failed',
        'data': {
          'err': {
            'InstructionError': [
              1,
              {'Custom': 42},
            ],
          },
        },
      },
    };
    await expectLater(
      send(),
      throwsA(
        isA<TransactionPreflightFailed>().having(
          (error) => error.err,
          'err',
          TransactionExecutionError.instruction(
            instructionIndex: InstructionIndex(1),
            kind: 'Custom',
            customCode: CustomProgramErrorCode(42),
          ),
        ),
      ),
    );
    expect(attempts, 1);
  });

  test(
    'preserves preflight failures with missing or unknown details',
    () async {
      for (final data in [
        null,
        {'err': 42},
      ]) {
        response = {
          'error': {
            'code': -32002,
            'message': 'Transaction simulation failed',
            'data': data,
          },
        };
        await expectLater(
          send(),
          throwsA(
            isA<TransactionPreflightFailed>()
                .having((error) => error.err, 'err', isNull)
                .having(
                  (error) => error.cause,
                  'cause',
                  isA<JsonRpcServerError>(),
                ),
          ),
        );
      }
    },
  );

  test('distinguishes an RPC rejection from an unknown outcome', () async {
    response = {
      'error': {'code': -32003, 'message': 'Signature verification failed'},
    };
    await expectLater(
      send(),
      throwsA(
        isA<TransactionSendRejected>().having(
          (error) => error.cause,
          'cause',
          isA<JsonRpcServerError>().having(
            (error) => error.code,
            'code',
            -32003,
          ),
        ),
      ),
    );
    expect(attempts, 1);
  });

  test('does not resubmit after receiving an invalid signature', () async {
    for (final invalid in ['0', '1' * 63, '1' * 65]) {
      response = {'result': invalid};
      await expectLater(
        send(),
        throwsA(
          isA<TransactionSendOutcomeUnknown>().having(
            (error) => error.cause,
            'cause',
            isA<TransactionSignatureException>(),
          ),
        ),
      );
    }
    expect(attempts, 3);
  });

  test('does not accept a non-string result', () async {
    response = {'result': null};
    await expectLater(
      send(),
      throwsA(
        isA<TransactionSendOutcomeUnknown>().having(
          (error) => error.cause,
          'cause',
          isA<JsonRpcInvalidResponse>(),
        ),
      ),
    );
    expect(attempts, 1);
  });

  test('does not resubmit on an HTTP failure', () async {
    status = 502;
    await expectLater(
      send(),
      throwsA(
        isA<TransactionSendOutcomeUnknown>().having(
          (error) => error.cause,
          'cause',
          isA<JsonRpcHttpError>(),
        ),
      ),
    );
    expect(attempts, 1);
  });

  test('does not resubmit after losing the connection', () async {
    failConnection = true;
    await expectLater(
      send(),
      throwsA(
        isA<TransactionSendOutcomeUnknown>().having(
          (error) => error.cause,
          'cause',
          isA<http.ClientException>(),
        ),
      ),
    );
    expect(attempts, 1);
  });
}
