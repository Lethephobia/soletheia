import 'dart:convert';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:test/test.dart';

void main() {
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
        jsonEncode({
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
      client: JsonRpcClient(endpoint, client: httpClient),
    );
    return reader.fetchBySignature(signature);
  }

  test(
    'reads legacy signer and writable partitions and preserves account order',
    () async {
      final tx = (await fetch(result))!;
      expect(tx.signature, signature);
      expect(tx.signatures, [signature, second]);
      expect(tx.version, TransactionVersion.legacy);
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
