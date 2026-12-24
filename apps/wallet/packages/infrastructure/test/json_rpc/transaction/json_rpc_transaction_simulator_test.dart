import 'dart:convert';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/token.dart';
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

  final endpoint = Uri.https('rpc.example');
  final transaction = SignableTransaction(Uint8List.fromList([1, 0, 254, 255]));
  final minContextSlot = Slot(120);
  final maxU64 = (BigInt.one << 64) - BigInt.one;
  late TransactionSimulator simulator;
  late Map<String, Object?> value;
  late Map<String, Object?> result;
  late Map<String, Object?> response;
  late int status;
  late int attempts;

  setUp(() {
    value = {'err': null};
    result = {
      'context': {'slot': 121},
      'value': value,
    };
    response = {'result': result};
    status = 200;
    attempts = 0;
    final client = MockClient((request) async {
      attempts++;
      expect(request.url, endpoint);
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['method'], 'simulateTransaction');
      expect(body['params'], [
        base64Encode(transaction.bytes),
        {
          'encoding': 'base64',
          'commitment': 'confirmed',
          'sigVerify': false,
          'replaceRecentBlockhash': false,
          'minContextSlot': minContextSlot.value,
        },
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
    simulator = JsonRpcTransactionSimulator(
      client: JsonRpcClient(
        endpoint,
        deserializer: const RustJsonDeserializer(),
        client: client,
      ),
    );
  });

  Future<TransactionSimulation> simulate() {
    return simulator.simulate(transaction, minContextSlot: minContextSlot);
  }

  test(
    'simulates the original bytes and decodes usage, fee and return data',
    () async {
      final program = AccountAddress(Uint8List(32)..last = 3);
      value.addAll({
        'logs': ['Program log: transfer'],
        'unitsConsumed': 1714,
        'loadedAccountsDataSize': 413,
        'fee': 5000,
        'returnData': {
          'programId': program.toBase58(),
          'data': ['AP8=', 'base64'],
        },
      });
      final simulation = await simulate();
      expect(attempts, 1);
      expect(simulation.contextSlot, Slot(121));
      expect(simulation.err, isNull);
      expect(simulation.logs, ['Program log: transfer']);
      expect(simulation.unitsConsumed, ComputeUnits(BigInt.from(1714)));
      expect(simulation.loadedAccountsDataSize, TransactionByteSize(413));
      expect(simulation.fee, Lamports(BigInt.from(5000)));
      expect(simulation.returnData?.programId, program);
      expect(simulation.returnData?.data, [0, 255]);
    },
  );

  test('preserves u64 precision and token account indices', () async {
    final mint = AccountAddress(Uint8List(32)..last = 4);
    final owner = AccountAddress(Uint8List(32)..last = 5);
    value.addAll({
      'fee': maxU64,
      'unitsConsumed': maxU64,
      'preBalances': [maxU64, 0],
      'postBalances': [0, 0],
      'preTokenBalances': [],
      'postTokenBalances': [
        {
          'accountIndex': 1,
          'mint': mint.toBase58(),
          'owner': owner.toBase58(),
          'uiTokenAmount': {'amount': maxU64.toString(), 'decimals': 6},
        },
      ],
    });
    final simulation = await simulate();
    expect(simulation.fee, Lamports(maxU64));
    expect(simulation.unitsConsumed, ComputeUnits(maxU64));
    expect(simulation.preBalances, [Lamports(maxU64), Lamports(BigInt.zero)]);
    expect(simulation.postBalances, [
      Lamports(BigInt.zero),
      Lamports(BigInt.zero),
    ]);
    expect(simulation.preTokenBalances, isEmpty);
    expect(
      simulation.postTokenBalances?.single,
      TransactionTokenBalance(
        accountIndex: TransactionAccountIndex(1),
        mint: MintAccountAddress(mint),
        owner: owner,
        amount: TokenAmount(maxU64),
        decimals: TokenDecimals(6),
      ),
    );
  });

  test('returns a program failure together with its logs and usage', () async {
    value.addAll({
      'err': {
        'InstructionError': [
          1,
          {'Custom': 6001},
        ],
      },
      'logs': ['Program log: rejected'],
      'unitsConsumed': 420,
    });
    final simulation = await simulate();
    expect(
      simulation.err,
      TransactionExecutionError.instruction(
        instructionIndex: InstructionIndex(1),
        kind: 'Custom',
        customCode: CustomProgramErrorCode(6001),
      ),
    );
    expect(simulation.logs, ['Program log: rejected']);
    expect(simulation.unitsConsumed, ComputeUnits(BigInt.from(420)));
    expect(attempts, 1);
  });

  test(
    'keeps unavailable measurements null on a pre-execution error',
    () async {
      result['context'] = {'slot': minContextSlot.value};
      value.addAll({'err': 'BlockhashNotFound', 'logs': null, 'fee': null});
      expect(
        await simulate(),
        TransactionSimulation(
          contextSlot: minContextSlot,
          err: const TransactionExecutionError.transaction('BlockhashNotFound'),
        ),
      );
    },
  );

  test('distinguishes zero measurements from missing measurements', () async {
    value.addAll({
      'logs': [],
      'unitsConsumed': 0,
      'loadedAccountsDataSize': 0,
      'fee': 0,
    });
    final simulation = await simulate();
    expect(simulation.logs, isEmpty);
    expect(simulation.unitsConsumed, ComputeUnits(BigInt.zero));
    expect(simulation.loadedAccountsDataSize, TransactionByteSize(0));
    expect(simulation.fee, Lamports(BigInt.zero));
  });

  test(
    'rejects stale context, missing execution status and invalid fields',
    () async {
      final failure = throwsA(isA<TransactionSimulationFailed>());
      result['context'] = {'slot': 119};
      await expectLater(simulate(), failure);
      result['context'] = {'slot': 120};
      result['value'] = <String, Object?>{};
      await expectLater(simulate(), failure);
      for (final invalid in [
        {
          'err': {
            'InstructionError': [0],
          },
        },
        {
          'logs': ['first', 2],
        },
        {'unitsConsumed': BigInt.one << 64},
        {'loadedAccountsDataSize': 1 << 32},
        {'fee': -1},
        {
          'returnData': {
            'programId': '1' * 32,
            'data': ['AP8=', 'base58'],
          },
        },
        {
          'preBalances': [1, 2],
          'postBalances': [1],
        },
        {
          'postBalances': [maxU64 + BigInt.one],
        },
      ]) {
        result['value'] = {'err': null, ...invalid};
        await expectLater(simulate(), failure, reason: invalid.toString());
      }
    },
  );

  test(
    'preserves RPC and HTTP failures separately from execution errors',
    () async {
      response = {
        'error': {'code': -32005, 'message': 'Node is unhealthy'},
      };
      await expectLater(
        simulate(),
        throwsA(
          isA<TransactionSimulationFailed>().having(
            (error) => error.cause,
            'cause',
            isA<JsonRpcServerError>(),
          ),
        ),
      );
      status = 503;
      await expectLater(
        simulate(),
        throwsA(
          isA<TransactionSimulationFailed>().having(
            (error) => error.cause,
            'cause',
            isA<JsonRpcHttpError>(),
          ),
        ),
      );
    },
  );
}
