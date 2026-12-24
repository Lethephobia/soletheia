import 'dart:convert';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/token.dart';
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

  AccountAddress key(int n) => AccountAddress(Uint8List(32)..last = n);
  final signature = TransactionSignature(Uint8List(64)..last = 1);
  final second = TransactionSignature(Uint8List(64)..last = 2);
  final endpoint = Uri.parse('https://example.test');
  late Map<String, Object?> header;
  late Map<String, Object?> message;
  late Map<String, Object?> meta;
  late Map<String, Object?> result;

  setUp(() {
    header = {
      'numRequiredSignatures': 2,
      'numReadonlySignedAccounts': 1,
      'numReadonlyUnsignedAccounts': 1,
    };
    message = {
      'header': header,
      'accountKeys': [for (var i = 0; i < 4; i++) key(i).toBase58()],
      'recentBlockhash': key(9).toBase58(),
      'instructions': [
        {
          'programIdIndex': 3,
          'accounts': [2, 0, 2],
          'data': '12',
          'stackHeight': null,
        },
        {'programIdIndex': 3, 'accounts': [], 'data': '', 'stackHeight': 1},
      ],
    };
    meta = {'fee': 10000, 'err': null, 'innerInstructions': []};
    result = {
      'version': 'legacy',
      'slot': 42,
      'blockTime': 1700000000,
      'transaction': {
        'signatures': [signature.toBase58(), second.toBase58()],
        'message': message,
      },
      'meta': meta,
    };
  });

  Future<Transaction?> fetch(
    Object? response, {
    int? errorCode,
    int status = 200,
  }) async {
    final httpClient = MockClient((request) async {
      expect(request.url, endpoint);
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['method'], 'getTransaction');
      expect(body['params'], [
        signature.toBase58(),
        {
          'commitment': 'confirmed',
          'encoding': 'json',
          'maxSupportedTransactionVersion': 1,
        },
      ]);
      return http.Response(
        JsonRpcValueEncoder.encode({
          'jsonrpc': '2.0',
          'id': body['id'],
          if (errorCode == null)
            'result': response
          else
            'error': {'code': errorCode, 'message': 'RPC failed'},
        }),
        status,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    addTearDown(httpClient.close);
    final TransactionReader reader = JsonRpcTransactionReader(
      client: JsonRpcClient(
        endpoint,
        deserializer: const RustJsonDeserializer(),
        client: httpClient,
      ),
    );
    return reader.fetchBySignature(signature);
  }

  group('watchBySignature', () {
    late int calls;
    late int missing;
    late TransactionReader reader;

    setUp(() {
      calls = 0;
      missing = 1;
      final client = MockClient((request) async {
        calls++;
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['method'], 'getTransaction');
        expect(body['params'][0], signature.toBase58());
        return http.Response(
          jsonEncode({
            'jsonrpc': '2.0',
            'id': body['id'],
            'result': calls <= missing ? null : result,
          }),
          200,
        );
      });
      addTearDown(client.close);
      reader = JsonRpcTransactionReader(
        client: JsonRpcClient(
          endpoint,
          deserializer: const TestJsonDeserializer(),
          client: client,
        ),
        config: const JsonRpcTransactionReaderConfig(
          notFoundRetryDelays: [Duration(seconds: 1), Duration(seconds: 2)],
        ),
      );
    });

    test(
      'waits for an initially missing transaction and stops after success',
      () {
        fakeAsync((time) {
          final values = <Transaction?>[];
          var done = false;
          reader
              .watchBySignature(signature)
              .listen(values.add, onDone: () => done = true);
          time.elapse(const Duration(milliseconds: 999));
          expect(calls, 1);
          expect(values, isEmpty);
          time.elapse(const Duration(milliseconds: 1));
          expect(values.single?.signature, signature);
          expect(done, isTrue);
          time.elapse(const Duration(minutes: 1));
          expect(calls, 2);
        });
      },
    );

    test('emits null only after exhausting the not-found backoff', () {
      fakeAsync((time) {
        missing = 10;
        final values = <Transaction?>[];
        reader.watchBySignature(signature).listen(values.add);
        time.elapse(const Duration(seconds: 2));
        expect(calls, 2);
        expect(values, isEmpty);
        time.elapse(const Duration(minutes: 1));
        expect(calls, 3);
        expect(values, [null]);
        expect(time.nonPeriodicTimerCount, 0);
      });
    });

    test('cancels the pending lookup on disposal', () {
      fakeAsync((time) {
        final subscription = reader.watchBySignature(signature).listen(null);
        time.flushMicrotasks();
        subscription.cancel();
        time.elapse(const Duration(minutes: 1));
        expect(calls, 1);
        expect(time.nonPeriodicTimerCount, 0);
      });
    });
  });

  test(
    'reads legacy signer and writable partitions and preserves account order',
    () async {
      final tx = (await fetch(result))!;
      expect(tx.signature, signature);
      expect(tx.signatures, [signature, second]);
      expect(tx.version, TransactionVersion.legacy);
      expect(tx.recentBlockhash, Blockhash.fromBase58(key(9).toBase58()));
      expect(tx.serializedSize, TransactionByteSize(305));
      expect(tx.version.sizeLimit, TransactionByteSize(1232));
      expect(tx.heapSize, TransactionByteSize(32768));
      expect(tx.slot, Slot(42));
      expect(tx.blockTime, BlockTime.fromUnixSeconds(1700000000));
      expect(tx.feePayer.pubkey, key(0));
      expect(tx.accounts.map((a) => (a.signer, a.writable)), [
        (true, true),
        (true, false),
        (false, true),
        (false, false),
      ]);
      expect(
        tx.accounts.map((a) => a.source),
        everyElement(TransactionAccountSource.transaction),
      );
      final instruction = tx.instructions.first;
      expect(tx.accountAt(instruction.programIdIndex).pubkey, key(3));
      expect(instruction.accounts.map(tx.accountAt).map((a) => a.pubkey), [
        key(2),
        key(0),
        key(2),
      ]);
      expect(instruction.data.bytes, [0, 1]);
      expect(instruction.stackHeight, isNull);
      expect(tx.instructions.last.data.bytes, isEmpty);
      expect(tx.instructions.last.stackHeight, InstructionStackHeight(1));
      expect(tx.meta!.fee, Lamports(BigInt.from(10000)));
      expect(tx.meta!.err, isNull);
      expect(tx.meta!.innerInstructions, isEmpty);
    },
  );

  test(
    'keeps exact native balances and the fee debit on a failed transaction',
    () async {
      final max = (BigInt.one << 64) - BigInt.one;
      meta['err'] = 'BlockhashNotFound';
      meta['preBalances'] = [max, 0, 0, 0];
      meta['postBalances'] = [max - BigInt.from(10000), 0, 0, 0];
      final snapshot = (await fetch(result))!.meta!;
      final change = snapshot.solBalanceChangeAt(TransactionAccountIndex(0))!;
      expect(change.before.value, max);
      expect(change.after.value - change.before.value, -snapshot.fee.value);
      expect(snapshot.solBalanceChangeAt(TransactionAccountIndex(1)), isNull);

      meta.remove('postBalances');
      expect(
        (await fetch(result))!.meta!
            .solBalanceChangeAt(TransactionAccountIndex(0)),
        isNull,
      );
    },
  );

  test('reads raw token amounts exactly and preserves missing owners and snapshots', () async {
    final mint = key(9).toBase58();
    meta['postTokenBalances'] = [
      {
        'accountIndex': 1,
        'mint': mint,
        'owner': key(0).toBase58(),
        'uiTokenAmount': {
          'amount': '18446744073709551615',
          'decimals': 9,
          'uiAmount': 18446744073.71,
        },
      },
      {
        'accountIndex': 2,
        'mint': mint,
        'uiTokenAmount': {'amount': '321', 'decimals': 9, 'uiAmount': null},
      },
    ];
    final snapshot = (await fetch(result))!.meta!;
    expect(snapshot.preTokenBalances, isNull);
    final balances = snapshot.postTokenBalances!;
    expect(balances.first.accountIndex, TransactionAccountIndex(1));
    expect(balances.first.owner, key(0));
    expect(balances.first.mint, MintAccountAddress(key(9)));
    expect(balances.first.amount.value, (BigInt.one << 64) - BigInt.one);
    expect(balances.first.decimals, TokenDecimals(9));
    expect(balances.last.owner, isNull);
    meta['preTokenBalances'] = [];
    expect((await fetch(result))!.meta!.preTokenBalances, isEmpty);
  });

  test('resolves v0 keys across tables and associates CPIs with the calling instruction', () async {
    result['version'] = 0;
    message['addressTableLookups'] = [
      for (final i in [10, 11])
        {
          'accountKey': key(i).toBase58(),
          'writableIndexes': [3],
          'readonlyIndexes': [1],
        },
    ];
    message['instructions'] = [
      {'programIdIndex': 3, 'accounts': [], 'data': ''},
      {
        'programIdIndex': 3,
        'accounts': [7, 4],
        'data': '1',
      },
    ];
    meta['loadedAddresses'] = {
      'writable': [key(4).toBase58(), key(5).toBase58()],
      'readonly': [key(6).toBase58(), key(7).toBase58()],
    };
    meta['innerInstructions'] = [
      {
        'index': 1,
        'instructions': [
          {
            'programIdIndex': 6,
            'accounts': [0, 5],
            'data': '2',
            'stackHeight': 2,
          },
          {
            'programIdIndex': 7,
            'accounts': [4],
            'data': '3',
            'stackHeight': 3,
          },
        ],
      },
    ];
    final tx = (await fetch(result))!;
    expect(tx.version, TransactionVersion.v0);
    // The two tables contribute 36 bytes each. CPI payloads are not on the wire.
    expect(tx.serializedSize, TransactionByteSize(377));
    expect(tx.version.sizeLimit, TransactionByteSize(1232));
    expect(tx.accounts.map((a) => a.pubkey), List.generate(8, key));
    expect(tx.accounts.skip(4).map((a) => (a.signer, a.writable, a.source)), [
      for (final writable in [true, true, false, false])
        (false, writable, TransactionAccountSource.lookupTable),
    ]);
    final group = tx.meta!.innerInstructions!.single;
    expect(group.index, InstructionIndex(1));
    expect(
      tx.accountAt(tx.instructions[group.index.value].accounts.first).pubkey,
      key(7),
    );
    expect(group.instructions.map((i) => i.stackHeight!.value), [2, 3]);
    expect(
      tx.accountAt(group.instructions.first.programIdIndex).pubkey,
      key(6),
    );
    expect(tx.accountAt(group.instructions.first.accounts.last).pubkey, key(5));
    expect(group.instructions.last.data.bytes, [2]);
  });

  test(
    'returns a failed v1 transaction even if CPI recording was unavailable',
    () async {
      result['version'] = 1;
      message['transactionConfig'] = {
        'computeUnitLimit': 200000,
        'heapSize': null,
        'loadedAccountsDataSizeLimit': 65536,
        'priorityFee': 5000,
      };
      meta['err'] = {
        'InstructionError': [
          1,
          {'Custom': 6012},
        ],
      };
      meta['innerInstructions'] = null;
      final tx = (await fetch(result))!;
      expect(tx.version, TransactionVersion.v1);
      expect(tx.serializedSize, TransactionByteSize(327));
      expect(tx.version.sizeLimit, TransactionByteSize(4096));
      expect(tx.heapSize, TransactionByteSize(32768));
      final config = tx.transactionConfig!;
      expect(config.computeUnitLimit?.value, BigInt.from(200000));
      expect(config.priorityFee, Lamports(BigInt.from(5000)));
      expect(config.heapSize, isNull);
      expect(config.loadedAccountsDataSizeLimit?.value, 65536);
      expect(tx.meta!.innerInstructions, isNull);
      expect(
        tx.meta!.err,
        TransactionExecutionError.instruction(
          instructionIndex: InstructionIndex(1),
          kind: 'Custom',
          customCode: CustomProgramErrorCode(6012),
        ),
      );
      expect(tx.instructions, hasLength(2));
    },
  );

  test(
    'preserves u64 amounts and distinguishes absent fields from zero',
    () async {
      final maxU64 = (BigInt.one << 64) - BigInt.one;
      result['version'] = 1;
      message['transactionConfig'] = {
        'computeUnitLimit': 0,
        'priorityFee': maxU64,
        'heapSize': 32768,
      };
      meta['computeUnitsConsumed'] = 0;
      meta['costUnits'] = maxU64;
      final tx = (await fetch(result))!;
      expect(tx.meta!.computeUnitsConsumed?.value, BigInt.zero);
      expect(tx.meta!.costUnits?.value, maxU64);
      expect(tx.transactionConfig!.priorityFee?.value, maxU64);
      expect(tx.transactionConfig!.heapSize?.value, 32768);
      expect(tx.transactionConfig!.loadedAccountsDataSizeLimit, isNull);
      expect(tx.transactionConfig!.computeUnitLimit?.value, BigInt.zero);
      for (final version in ['legacy', 0]) {
        result['version'] = version;
        message.remove('transactionConfig');
        meta.remove('costUnits');
        final older = (await fetch(result))!;
        expect(older.meta!.computeUnitsConsumed?.value, BigInt.zero);
        expect(older.meta!.costUnits, isNull);
        expect(older.transactionConfig, isNull);
      }
      result['version'] = 1;
      message['transactionConfig'] = {'heapSize': -1};
      await expectLater(fetch(result), throwsA(isA<TransactionReadFailed>()));
    },
  );

  test('counts compact lengths and the empty v0 lookup vector', () async {
    final instruction = {
      'programIdIndex': 3,
      'accounts': <int>[],
      'data': '1' * 127,
    };
    message['instructions'] = [instruction];
    expect((await fetch(result))!.serializedSize, TransactionByteSize(424));
    instruction['data'] = '1' * 128;
    expect((await fetch(result))!.serializedSize, TransactionByteSize(426));
    result['version'] = 0;
    expect((await fetch(result))!.serializedSize, TransactionByteSize(428));
  });

  test(
    'counts only present v1 fields including an explicit zero fee',
    () async {
      result['version'] = 1;
      message['transactionConfig'] = <String, Object?>{};
      expect((await fetch(result))!.serializedSize, TransactionByteSize(311));
      message['transactionConfig'] = {'priorityFee': 0, 'heapSize': 65536};
      final tx = (await fetch(result))!;
      expect(tx.serializedSize, TransactionByteSize(323));
      expect(tx.heapSize, TransactionByteSize(65536));
    },
  );

  for (final version in ['legacy', 0]) {
    test(
      'reads only top-level Compute Budget heap requests for $version',
      () async {
        result['version'] = version;
        final request = {
          'programIdIndex': 3,
          'accounts': <int>[],
          'data': InstructionData(Uint8List.fromList([1, 0, 0, 1, 0]))
              .toBase58(),
        };
        message['instructions'] = [request];
        expect((await fetch(result))!.heapSize, TransactionByteSize(32768));
        message['accountKeys'] = [
          for (var i = 0; i < 3; i++) key(i).toBase58(),
          'ComputeBudget111111111111111111111111111111',
        ];
        final tx = (await fetch(result))!;
        expect(tx.transactionConfig, isNull);
        expect(tx.heapSize, TransactionByteSize(65536));
        message['instructions'] = [request, request];
        expect((await fetch(result))!.heapSize, isNull);
        message['instructions'] = [request];
        request['data'] = '2';
        expect((await fetch(result))!.heapSize, isNull);
      },
    );
  }

  test('matches repeated programs by invocation order and depth, including failures', () async {
    final program = key(3).toBase58();
    meta['innerInstructions'] = [
      {
        'index': 0,
        'instructions': [
          for (final height in [2, 3, 2])
            {
              'programIdIndex': 3,
              'accounts': [],
              'data': '',
              'stackHeight': height,
            },
        ],
      },
    ];
    final logs = [
      'Program $program invoke [1]',
      'Program $program invoke [2]',
      'Program $program invoke [3]',
      'Program $program consumed 8 of 100 compute units',
      'Program $program success',
      'Program $program consumed 20 of 120 compute units',
      'Program $program success',
      'Program $program invoke [2]',
      'Program log: Program $program consumed 99 of 100 compute units',
      'Program $program success',
      'Program $program consumed 45 of 150 compute units',
      'Program $program success',
      'Program $program invoke [1]',
      'Program $program consumed 0 of 105 compute units',
      'Program $program failed: custom program error: 0x1',
    ];
    meta['logMessages'] = logs;
    final decoded = (await fetch(result))!.meta!;
    expect(decoded.logMessages, logs);
    expect(
      decoded.instructionLogRanges.map(
        (key, range) => MapEntry(key, range.messages(logs)),
      ),
      {
        (0, null): logs.sublist(0, 12),
        (0, 0): logs.sublist(1, 7),
        (0, 1): logs.sublist(2, 5),
        (0, 2): logs.sublist(7, 10),
        (1, null): logs.sublist(12),
      },
    );
    final usage = decoded.instructionComputeUnits;
    expect(usage.map((key, units) => MapEntry(key, units.value)), {
      (0, 1): BigInt.from(8),
      (0, 0): BigInt.from(20),
      (0, null): BigInt.from(45),
      (1, null): BigInt.zero,
    });
  });

  test('keeps confirmed measurements when logs truncate and omits unresolvable frames', () async {
    final program = key(3).toBase58();
    meta['innerInstructions'] = null;
    final logs = [
      'Program $program invoke [1]',
      'Program $program invoke [2]',
      'Program $program consumed 5 of 100 compute units',
      'Program $program success',
      'Program $program consumed 11 of 130 compute units',
      'Program $program success',
      'Program $program invoke [1]',
      'Log truncated',
      'Program $program consumed 12 of 119 compute units',
    ];
    meta['logMessages'] = logs;
    final decoded = (await fetch(result))!.meta!;
    expect(decoded.logMessages, logs);
    expect(
      decoded.instructionLogRanges.keys,
      unorderedEquals([(0, null), (1, null)]),
    );
    expect(
      decoded.instructionLogRanges[(0, null)]!.messages(logs),
      logs.sublist(0, 6),
    );
    expect(decoded.instructionLogRanges[(1, null)]!.messages(logs), [
      logs[6],
      'Log truncated',
    ]);
    expect(decoded.instructionComputeUnits, {
      (0, null): ComputeUnits(BigInt.from(11)),
    });
    meta['logMessages'] = ['Program ${key(2).toBase58()} invoke [1]', ...logs];
    expect((await fetch(result))!.meta!.instructionComputeUnits, isEmpty);
    expect((await fetch(result))!.meta!.instructionLogRanges, isEmpty);
    for (final missing in [null, <String>[]]) {
      meta['logMessages'] = missing;
      final absent = (await fetch(result))!.meta!;
      expect(absent.logMessages, missing);
      expect(absent.instructionLogRanges, isEmpty);
      expect(absent.instructionComputeUnits, isEmpty);
    }
  });

  test('retains the recorded prefix for each unfinished invocation', () async {
    final program = key(3).toBase58();
    meta['innerInstructions'] = [
      {
        'index': 0,
        'instructions': [
          {'programIdIndex': 3, 'accounts': [], 'data': '', 'stackHeight': 2},
        ],
      },
    ];
    final prefix = [
      'Program $program invoke [1]',
      'Program $program invoke [2]',
      'Program log: partial output',
    ];
    for (final hasMarker in [false, true]) {
      final logs = [...prefix, if (hasMarker) 'Log truncated'];
      meta['logMessages'] = logs;
      final decoded = (await fetch(result))!.meta!;
      expect(decoded.logMessages, logs);
      final ranges = decoded.instructionLogRanges;
      expect(ranges[(0, null)]!.messages(logs), [...prefix, 'Log truncated']);
      expect(ranges[(0, 0)]!.messages(logs), [
        ...prefix.skip(1),
        'Log truncated',
      ]);
      expect(ranges.containsKey((1, null)), isFalse);
    }
  });

  test(
    'skips an unlogged precompile without shifting instruction measurements',
    () async {
      final program = key(3).toBase58();
      message['accountKeys'] = [
        key(0).toBase58(),
        key(1).toBase58(),
        'Ed25519SigVerify111111111111111111111111111',
        program,
      ];
      message['instructions'] = [
        for (final index in [2, 3])
          {'programIdIndex': index, 'accounts': [], 'data': ''},
      ];
      meta['logMessages'] = [
        'Program $program invoke [1]',
        'Program $program consumed 40 of 100 compute units',
        'Program $program success',
      ];
      expect((await fetch(result))!.meta!.instructionComputeUnits, {
        (1, null): ComputeUnits(BigInt.from(40)),
      });
    },
  );

  test(
    'distinguishes an unavailable transaction from missing metadata',
    () async {
      expect(await fetch(null), isNull);
      result['meta'] = null;
      result['blockTime'] = null;
      final tx = (await fetch(result))!;
      expect(tx.meta, isNull);
      expect(tx.blockTime, isNull);
      expect(tx.accounts, hasLength(4));
    },
  );

  test('keeps version errors distinct from HTTP and RPC failures', () async {
    await expectLater(
      fetch(null, errorCode: -32015),
      throwsA(isA<UnsupportedTransactionVersion>()),
    );
    await expectLater(
      fetch(null, errorCode: -32603),
      throwsA(
        isA<TransactionReadFailed>().having(
          (e) => e.cause,
          'cause',
          isA<JsonRpcServerError>(),
        ),
      ),
    );
    await expectLater(
      fetch(null, status: 503),
      throwsA(
        isA<TransactionReadFailed>().having(
          (e) => e.cause,
          'cause',
          isA<JsonRpcHttpError>(),
        ),
      ),
    );
    result['version'] = 2;
    await expectLater(
      fetch(result),
      throwsA(isA<UnsupportedTransactionVersion>()),
    );
  });

  test(
    'accepts a CPI at the data limit and rejects an extra decoded byte',
    () async {
      final call = <String, Object?>{
        'programIdIndex': 3,
        'accounts': [],
        'data': '1' * 10240,
      };
      meta['innerInstructions'] = [
        {
          'index': 0,
          'instructions': [call],
        },
      ];
      final tx = (await fetch(result))!;
      final group = tx.meta!.innerInstructions!.single;
      expect(group.instructions.single.data.bytes, hasLength(10240));
      call['data'] = '1' * 10241;
      await expectLater(fetch(result), throwsA(isA<TransactionReadFailed>()));
    },
  );

  for (final (reason, corrupt) in <(String, void Function())>[
    (
      'unrelated signature',
      () {
        result['transaction'] = {
          'signatures': [second.toBase58(), signature.toBase58()],
          'message': message,
        };
      },
    ),
    ('missing blockhash', () => message.remove('recentBlockhash')),
    ('invalid blockhash', () => message['recentBlockhash'] = 'bad'),
    ('signature count mismatch', () => header['numRequiredSignatures'] = 1),
    ('readonly fee payer', () => header['numReadonlySignedAccounts'] = 2),
    ('invalid readonly count', () => header['numReadonlyUnsignedAccounts'] = 3),
    (
      'invalid public key',
      () => message['accountKeys'] = [
        key(0).toBase58(),
        'あ' * 32,
        key(2).toBase58(),
      ],
    ),
    (
      'invalid program index',
      () => message['instructions'] = [
        {'programIdIndex': 4, 'accounts': [], 'data': ''},
      ],
    ),
    (
      'negative account index',
      () => message['instructions'] = [
        {
          'programIdIndex': 3,
          'accounts': [-1],
          'data': '',
        },
      ],
    ),
    (
      'invalid Base58',
      () => message['instructions'] = [
        {'programIdIndex': 3, 'accounts': [], 'data': '0'},
      ],
    ),
    (
      'missing lookup addresses',
      () {
        result['version'] = 0;
        message['addressTableLookups'] = [
          {
            'accountKey': key(9).toBase58(),
            'writableIndexes': [1],
            'readonlyIndexes': [],
          },
        ];
      },
    ),
    (
      'invalid CPI parent',
      () => meta['innerInstructions'] = [
        {'index': 2, 'instructions': []},
      ],
    ),
    (
      'duplicate CPI group',
      () => meta['innerInstructions'] = List.filled(2, {
        'index': 1,
        'instructions': [],
      }),
    ),
    (
      'invalid CPI reference',
      () => meta['innerInstructions'] = [
        {
          'index': 0,
          'instructions': [
            {
              'programIdIndex': 3,
              'accounts': [4],
              'data': '',
            },
          ],
        },
      ],
    ),
  ]) {
    test('rejects $reason', () async {
      corrupt();
      await expectLater(fetch(result), throwsA(isA<TransactionReadFailed>()));
    });
  }
}
