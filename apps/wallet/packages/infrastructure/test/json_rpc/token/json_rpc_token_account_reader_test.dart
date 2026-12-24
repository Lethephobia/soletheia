import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:http/http.dart' as http;
import 'package:infrastructure/json_rpc.dart';
import 'package:infrastructure/rust.dart';
import 'package:infrastructure/src/json_rpc/token/get_balance.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  final owner = AccountAddress(Uint8List(32));
  final ownerText = base58.encode(owner.bytes);
  const original = 'TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA';
  const extensions = 'TokenzQdBNbLqP5VEhdkAS6EPFLC1PHnBqCXEpPxuEb';
  late HttpServer server;
  late int contextSlot;
  int? extensionSlot;
  late Uri endpoint;
  late http.Client httpClient;
  late StreamIterator<List<TokenAccount>> balances;
  late List<WebSocket> sockets;
  late List<Map<String, dynamic>> requests;
  late Map<String, List<Map<String, Object>>> accounts;
  StreamIterator<Lamports>? sol;
  late bool watchingSol;
  late int lamports;
  late bool rejectSocket;
  late bool rejectHttp;
  late Completer<void> subscribed;
  late Completer<void> disconnected;

  Uint8List tokenBytes(String mint, String amount, {String? accountOwner}) {
    final bytes = Uint8List(165)
      ..setAll(0, base58.decode(mint))
      ..setAll(32, base58.decode(accountOwner ?? ownerText))
      ..[108] = 1;
    ByteData.sublistView(
      bytes,
    ).setUint64(64, BigInt.parse(amount).toSigned(64).toInt(), Endian.little);
    return bytes;
  }

  Map<String, Object> token(
    String mint,
    String amount, {
    int key = 1,
    String? accountOwner,
    String programId = original,
  }) {
    return {
      'pubkey': base58.encode(Uint8List(32)..last = key),
      'account': {
        'owner': programId,
        'executable': false,
        'lamports': 456,
        'data': [
          base64Encode(tokenBytes(mint, amount, accountOwner: accountOwner)),
          'base64',
        ],
      },
    };
  }

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    endpoint = Uri.parse('http://127.0.0.1:${server.port}/rpc?key=test');
    httpClient = http.Client();
    sockets = [];
    requests = [];
    accounts = {original: [], extensions: []};
    sol = null;
    watchingSol = false;
    lamports = 123;
    contextSlot = 123;
    extensionSlot = null;
    rejectSocket = false;
    rejectHttp = false;
    subscribed = Completer();
    disconnected = Completer();
    final requestIds = <String>{};
    server.listen((request) async {
      expect(request.uri.path, '/rpc');
      expect(request.uri.query, 'key=test');
      if (WebSocketTransformer.isUpgradeRequest(request)) {
        if (rejectSocket) {
          request.response.statusCode = 403;
          await request.response.close();
          return;
        }
        final socket = await WebSocketTransformer.upgrade(request);
        sockets.add(socket);
        final subscriptionIds = <int>{};
        socket.listen(
          (message) {
            final rpc = jsonDecode(message as String) as Map<String, dynamic>;
            final id = rpc['id'] as String;
            expect(requestIds.add(id), isTrue);
            final params = rpc['params'] as List;
            final int subscriptionId;
            if (rpc['method'] == 'accountSubscribe') {
              expect(watchingSol, isTrue);
              subscriptionId = 100;
              expect(params.first, ownerText);
            } else {
              expect(watchingSol, isFalse);
              expect(rpc['method'], 'programSubscribe');
              expect(params.first, isIn([original, extensions]));
              subscriptionId = params.first == original ? 101 : 102;
              expect(params.last['filters'], [
                {
                  'memcmp': {'offset': 32, 'bytes': ownerText},
                },
              ]);
            }
            expect(subscriptionIds.add(subscriptionId), isTrue);
            socket.add(
              jsonEncode({
                'jsonrpc': '2.0',
                'id': id,
                'result': subscriptionId,
              }),
            );
            if (subscriptionIds.length == (watchingSol ? 1 : 2)) {
              subscribed.complete();
            }
          },
          onDone: () {
            if (!disconnected.isCompleted) disconnected.complete();
          },
        );
        return;
      }
      final rpc = jsonDecode(
        await utf8.decoder.bind(request).join(),
      ) as Map<String, dynamic>;
      requests.add(rpc);
      final params = rpc['params'] as List;
      if (rpc['method'] != 'getMultipleAccounts') {
        expect(params.first, ownerText);
      }
      if (rpc['method'] == 'getTokenAccountsByOwner') {
        expect(params.last['encoding'], 'base64');
      }
      final value = switch (rpc['method']) {
        'getBalance' => lamports,
        'getMultipleAccounts' => [
          for (final key in params.first as List)
            accounts.values
                .expand((items) => items)
                .where((item) => item['pubkey'] == key)
                .firstOrNull?['account'],
        ],
        _ => accounts[params[1]['programId']],
      };
      request.response.write(
        jsonEncode({
          'jsonrpc': '2.0',
          'id': rpc['id'],
          if (rejectHttp)
            'error': {'code': -1}
          else
            'result': {
              'context': {
                'slot':
                    rpc['method'] == 'getTokenAccountsByOwner' &&
                        params[1]['programId'] == extensions
                    ? extensionSlot ?? contextSlot
                    : contextSlot,
              },
              'value': value,
            },
        }),
      );
      await request.response.close();
    });
  });
  tearDown(() async {
    if (watchingSol) {
      await sol?.cancel();
    } else {
      await balances.cancel();
    }
    httpClient.close();
    for (final socket in sockets) {
      await socket.close();
    }
    await server.close(force: true);
  });

  void watch({Duration interval = const Duration(minutes: 1)}) {
    final reader = JsonRpcTokenAccountReader(
      associatedTokenAccountAddressDeriver:
          const RustAssociatedTokenAccountAddressDeriver(),
      client: JsonRpcClient(
        endpoint,
        deserializer: const RustJsonDeserializer(),
        client: httpClient,
      ),
      webSocketClient: JsonRpcWebSocketClient(
        endpoint.replace(scheme: 'ws'),
        deserializer: const RustJsonDeserializer(),
        config: const JsonRpcWebSocketClientConfig(
          reconnectInterval: Duration(milliseconds: 20),
        ),
      ),
      config: JsonRpcTokenAccountReaderConfig(refreshInterval: interval),
    );
    balances = StreamIterator(reader.watchByOwner(owner));
  }

  test(
    'reads only changed accounts, including additions and closures',
    () async {
      accounts[original] = [
        token(ownerText, '5'),
        token(ownerText, '8', key: 2),
      ];
      watch();
      await balances.moveNext();
      await subscribed.future;
      await balances.moveNext();
      requests.clear();

      Future<void> notify(int key, int subscription) async {
        contextSlot++;
        final address = base58.encode(Uint8List(32)..last = key);
        sockets.single.add(
          jsonEncode({
            'jsonrpc': '2.0',
            'method': 'programNotification',
            'params': {
              'subscription': subscription,
              'result': {
                'context': {'slot': contextSlot},
                'value': {'pubkey': address},
              },
            },
          }),
        );
        expect(await balances.moveNext(), isTrue);
        expect(requests.single['method'], 'getMultipleAccounts');
        expect(requests.single['params'].first, [address]);
        expect(requests.single['params'].last['minContextSlot'], contextSlot);
        requests.clear();
      }

      accounts[original]![0] = token(ownerText, '10');
      await notify(1, 101);
      expect(balances.current.map((a) => a.amount.value.toInt()), [10, 8]);
      accounts[extensions] = [
        token(ownerText, '1', key: 3, programId: extensions),
      ];
      await notify(3, 102);
      expect(balances.current.last.program, TokenProgram.token2022);
      accounts[original]!.removeAt(0);
      await notify(1, 101);
      expect(balances.current.map((a) => a.amount.value.toInt()), [8, 1]);
      accounts[original]![0] = token(
        ownerText,
        '8',
        key: 2,
        accountOwner: base58.encode(Uint8List(32)..last = 20),
      );
      await notify(2, 101);
      expect(balances.current.single.program, TokenProgram.token2022);
    },
  );

  test('reads frozen state, delegation and close authority by owner', () async {
    final delegate = AccountAddress(Uint8List(32)..last = 77);
    final closeAuthority = AccountAddress(Uint8List(32)..last = 78);
    final bytes = tokenBytes(ownerText, '1')
      ..[72] = 1
      ..setAll(76, delegate.bytes)
      ..[108] = 2
      ..[129] = 1
      ..setAll(133, closeAuthority.bytes);
    ByteData.sublistView(bytes).setUint64(121, 123456, Endian.little);
    final entry = token(ownerText, '1');
    (entry['account']! as Map<String, Object>)['data'] = [
      base64Encode(bytes),
      'base64',
    ];
    accounts[original] = [entry];
    watch();
    expect(await balances.moveNext(), isTrue);
    await subscribed.future;
    expect(balances.current.single.frozen, isTrue);
    expect(balances.current.single.delegate, delegate);
    expect(
      balances.current.single.delegatedAmount,
      TokenAmount(BigInt.from(123456)),
    );
    expect(balances.current.single.closeAuthority, closeAuthority);
    expect(balances.current.single.isNative, isNull);
  });

  test('identifies the associated address for each token program', () async {
    // Reference addresses from solana find-program-derived-address.
    const mint = 'So11111111111111111111111111111111111111112';
    const originalAta = 'aqxoAhCwpy3oB1BpNw9hL1HdLYLgPpbPjzxDrrQj3Fs';
    const extensionsAta = '2sZUUBGq1i6aE47ZoxCaCW89jmYm2EXLPPmNMgMDXHMS';
    accounts[original] = [
      {...token(mint, '0'), 'pubkey': originalAta},
      token(mint, '10'),
    ];
    accounts[extensions] = [
      {...token(mint, '2', programId: extensions), 'pubkey': extensionsAta},
      token(mint, '3', key: 2, programId: extensions),
    ];
    watch();
    expect(await balances.moveNext(), isTrue);
    await subscribed.future;
    final associated = balances.current.singleWhere(
      (a) => base58.encode(a.address.value.bytes) == originalAta,
    );
    expect(associated.owner, owner);
    expect(associated.program, TokenProgram.original);
    final token2022 = balances.current.singleWhere(
      (a) => base58.encode(a.address.value.bytes) == extensionsAta,
    );
    expect(token2022.program, TokenProgram.token2022);
    expect(
      {
        for (final account in balances.current)
          base58.encode(account.address.value.bytes): account.isAssociated,
      },
      {
        originalAta: true,
        extensionsAta: true,
        base58.encode(Uint8List(32)..last = 1): false,
        base58.encode(Uint8List(32)..last = 2): false,
      },
    );
  });

  test(
    'loads both programs, discovers a mint, and reconciles after reconnect',
    () async {
      accounts[original] = [
        token(ownerText, '9007199254740993'),
        token(ownerText, '2', key: 2),
        token(ownerText, '0', key: 3),
      ];
      watch();
      expect(await balances.moveNext(), isTrue);
      expect(
        requests.map((r) => r['method']),
        everyElement('getTokenAccountsByOwner'),
      );
      expect(balances.current, [
        for (final (key, raw) in [(1, '9007199254740993'), (2, '2'), (3, '0')])
          TokenAccount(
            lamports: Lamports(BigInt.from(456)),
            data: AccountData(tokenBytes(ownerText, raw)),
            program: TokenProgram.original,
            owner: owner,
            delegatedAmount: TokenAmount(BigInt.zero),
            isAssociated: false,
            address: TokenAccountAddress(
              AccountAddress(Uint8List(32)..last = key),
            ),
            mint: MintAccountAddress(owner),
            amount: TokenAmount(BigInt.parse(raw)),
          ),
      ]);
      await subscribed.future;
      // Wait for the full read after both subscriptions are acknowledged.
      expect(await balances.moveNext(), isTrue);
      requests.clear();
      final newMint = base58.encode(Uint8List.fromList(List.filled(32, 1)));
      accounts[extensions] = [
        token(newMint, '0', key: 4, programId: extensions),
      ];
      sockets.single.add(
        jsonEncode({
          'jsonrpc': '2.0',
          'method': 'programNotification',
          'params': {
            'subscription': 102,
            'result': {
              'context': {'slot': 42},
            },
          },
        }),
      );
      expect(await balances.moveNext(), isTrue);
      expect(
        balances.current.map((t) => base58.encode(t.mint.value.bytes)),
        contains(newMint),
      );
      expect(
        requests.map((r) => r['method']),
        everyElement('getTokenAccountsByOwner'),
      );
      expect(requests.first['params'].last['minContextSlot'], 123);

      subscribed = Completer();
      accounts[original] = [];
      await sockets.single.close();
      expect(await balances.moveNext(), isTrue);
      expect(balances.current.single.amount, TokenAmount(BigInt.zero));
      expect(base58.encode(balances.current.single.mint.value.bytes), newMint);
      expect(sockets.length, 2);
    },
  );

  test(
    'cancelling the watch closes its socket and leaves HTTP usable',
    () async {
      watch();
      await balances.moveNext();
      await subscribed.future;
      await balances.cancel();
      await disconnected.future;
      final rpc = JsonRpcClient(
        endpoint,
        deserializer: const RustJsonDeserializer(),
        client: httpClient,
      );
      final response = await rpc.call(
        GetBalance(ownerText, commitment: 'confirmed', minContextSlot: 0),
      );
      expect(response.result.balance, Lamports(BigInt.from(lamports)));
    },
  );

  void watchSol({Duration interval = const Duration(minutes: 1)}) {
    watchingSol = true;
    final reader = JsonRpcSolBalanceReader(
      client: JsonRpcClient(
        endpoint,
        deserializer: const RustJsonDeserializer(),
        client: httpClient,
      ),
      webSocketClient: JsonRpcWebSocketClient(
        endpoint.replace(scheme: 'ws'),
        deserializer: const RustJsonDeserializer(),
      ),
      config: JsonRpcSolBalanceReaderConfig(refreshInterval: interval),
    );
    sol = StreamIterator(reader.watch(owner));
  }

  test(
    'SOL watches only the owner and refreshes at the notified slot',
    () async {
      watchSol();
      expect(await sol!.moveNext(), isTrue);
      expect(sol!.current, Lamports(BigInt.from(123)));
      await subscribed.future;
      expect(await sol!.moveNext(), isTrue);
      expect(requests.map((r) => r['method']), everyElement('getBalance'));
      requests.clear();
      lamports = 222;
      sockets.single.add(
        jsonEncode({
          'jsonrpc': '2.0',
          'method': 'accountNotification',
          'params': {
            'subscription': 100,
            'result': {
              'context': {'slot': 43},
            },
          },
        }),
      );
      expect(await sol!.moveNext(), isTrue);
      expect(sol!.current, Lamports(BigInt.from(222)));
      expect(requests.single['method'], 'getBalance');

      expect(requests.single['params'].last['minContextSlot'], 123);
      await sol!.cancel();
      await disconnected.future;
    },
  );

  test('reports failed SOL reads', () async {
    rejectHttp = rejectSocket = true;
    watchSol();
    await expectLater(sol!.moveNext(), throwsA(isA<SolBalanceReadFailed>()));
  });

  test('refreshes over HTTP when WebSocket upgrades are denied', () async {
    rejectSocket = true;
    watch(interval: const Duration(milliseconds: 40));
    expect(await balances.moveNext(), isTrue);
    accounts[original] = [token(ownerText, '321')];
    expect(await balances.moveNext(), isTrue);
    expect(balances.current.single.amount, TokenAmount(BigInt.from(321)));
  });

  test(
    'rejects a token account owned by a different program than requested',
    () async {
      rejectSocket = true;
      accounts[original] = [token(ownerText, '1', programId: extensions)];
      watch();
      await expectLater(
        balances.moveNext(),
        throwsA(isA<TokenAccountReadFailed>()),
      );
    },
  );

  test(
    'rejects an account with the correct program but a different token owner',
    () async {
      rejectSocket = true;
      accounts[original] = [
        token(ownerText, '1', accountOwner: '11111111111111111111111111111112'),
      ];
      watch();
      await expectLater(
        balances.moveNext(),
        throwsA(isA<TokenAccountReadFailed>()),
      );
    },
  );

  for (final program in [original, extensions]) {
    test(
      'rejects a duplicate address when the second entry belongs to $program',
      () async {
        rejectSocket = true;
        accounts[original] = [token(ownerText, '1')];
        accounts[program]!.add(token(ownerText, '2', programId: program));
        watch();
        await expectLater(
          balances.moveNext(),
          throwsA(isA<TokenAccountReadFailed>()),
        );
      },
    );
  }

  test(
    'SOL polling rejects a response older than the last HTTP snapshot',
    () async {
      rejectSocket = true;
      watchSol(interval: const Duration(milliseconds: 60));
      expect(await sol!.moveNext(), isTrue);
      contextSlot = 122;
      lamports = 0;
      await expectLater(sol!.moveNext(), throwsA(isA<SolBalanceReadFailed>()));
      expect(requests.last['params'].last['minContextSlot'], 123);
    },
  );

  test('both token programs use the highest successful HTTP slot', () async {
    rejectSocket = true;
    extensionSlot = 130;
    watch(interval: const Duration(milliseconds: 60));
    expect(await balances.moveNext(), isTrue);
    contextSlot = 129;
    await expectLater(
      balances.moveNext(),
      throwsA(isA<TokenAccountReadFailed>()),
    );
    expect(requests.last['params'].last['minContextSlot'], 130);
  });

  test('rejects invalid binary token account data', () async {
    rejectSocket = true;
    final invalid = token(ownerText, '1');
    (invalid['account']! as Map<String, Object>)['data'] = ['AA==', 'base64'];
    accounts[original] = [invalid];
    watch();
    await expectLater(
      balances.moveNext(),
      throwsA(isA<TokenAccountReadFailed>()),
    );
  });

  test('reports failed RPC reads as errors', () async {
    rejectHttp = rejectSocket = true;
    watch();
    await expectLater(
      balances.moveNext(),
      throwsA(isA<TokenAccountReadFailed>()),
    );
  });
}
