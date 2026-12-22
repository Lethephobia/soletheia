import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:application/network.dart';
import 'package:application/transaction.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:infrastructure/rust.dart';
import 'package:test/test.dart';

import '../../support/transaction_history_rpc_fixture.dart';

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  late TransactionHistoryRpcFixture rpc;
  late JsonRpcTransactionHistoryReader reader;
  final signature = TransactionHistoryRpcFixture.signature;

  setUp(() {
    rpc = TransactionHistoryRpcFixture();
    reader = rpc.reader();
  });

  Future<TransactionHistoryWindow> fetch(
    TransactionHistoryWindowRequest window,
  ) {
    return reader.fetchByAddress(rpc.address, window: window);
  }

  StreamIterator<TransactionHistoryWindow> watch(
    TransactionHistoryWindowRequest window,
  ) {
    final iterator = StreamIterator(
      reader.watchByAddress(rpc.address, window: window),
    );
    addTearDown(iterator.cancel);
    return iterator;
  }

  List<TransactionSignature> signatures(TransactionHistoryWindow window) {
    return window.entries.map((entry) => entry.signature).toList();
  }

  test('latest and older pages expose exclusive cursors in RPC order even within a slot', () async {
    rpc.prepend(1, 4);
    final head = await fetch(
      TransactionHistoryWindowRequest.latest(
        limit: TransactionHistoryWindowLimit(2),
      ),
    );
    expect(signatures(head), [signature(4), signature(3)]);
    expect(head.startCursor, signature(4));
    expect(head.endCursor, signature(3));
    expect(head.hasOlder, isTrue);
    expect(head.hasNewer, isFalse);
    final tail = await fetch(
      TransactionHistoryWindowRequest.olderThan(
        head.endCursor!,
        limit: TransactionHistoryWindowLimit(2),
      ),
    );
    expect(signatures(tail), [signature(2), signature(1)]);
    expect(tail.hasOlder, isFalse);
    expect(tail.hasNewer, isTrue);
    expect(rpc.requests.last['before'], signature(3).toBase58());
    final empty = await fetch(
      TransactionHistoryWindowRequest.olderThan(tail.endCursor!),
    );
    expect(empty.startCursor, isNull);
    expect(empty.endCursor, isNull);
    expect(empty.hasOlder, isFalse);
    expect(rpc.subscriptionCount, 0);
  });

  test(
    'checks for an older entry when the page exactly fills the RPC maximum',
    () async {
      rpc.prepend(1, 1000);
      final request = TransactionHistoryWindowRequest.latest(
        limit: TransactionHistoryWindowLimit(1000),
      );
      expect((await fetch(request)).hasOlder, isFalse);
      rpc.prepend(1001, 1001);
      final full = await fetch(request);
      expect(full.hasOlder, isTrue);
      expect(full.entries, hasLength(1000));
      expect(rpc.requests.map((r) => r['limit']), [1000, 1, 1000, 1]);
    },
  );

  test('newer pages are adjacent to the supplied signature even across several RPC pages', () async {
    rpc.prepend(1, 1070);
    final near = await fetch(
      TransactionHistoryWindowRequest.newerThan(
        signature(3),
        limit: TransactionHistoryWindowLimit(3),
      ),
    );
    expect(signatures(near), [signature(6), signature(5), signature(4)]);
    expect(near.hasNewer, isTrue);
    expect(near.hasOlder, isTrue);
    expect(rpc.requests.length, 3);
    final end = await fetch(
      TransactionHistoryWindowRequest.newerThan(
        signature(1067),
        limit: TransactionHistoryWindowLimit(3),
      ),
    );
    expect(signatures(end), [
      signature(1070),
      signature(1069),
      signature(1068),
    ]);
    expect(end.hasNewer, isFalse);
    expect(
      (await fetch(TransactionHistoryWindowRequest.newerThan(end.startCursor!)))
          .entries,
      isEmpty,
    );
    await expectLater(
      fetch(TransactionHistoryWindowRequest.newerThan(signature(2000))),
      throwsA(isA<TransactionHistoryCursorUnavailable>()),
    );
  });

  test('maps optional fields, confirmation and execution failures without dropping failed transactions', () async {
    rpc.prepend(1, 4);
    rpc.rows[0].addAll({
      'blockTime': 1700000000,
      'confirmationStatus': 'confirmed',
      'memo': 'memo',
      'transactionIndex': 0,
    });
    rpc.rows[1]['err'] = {
      'InstructionError': [
        2,
        {'Custom': 6000},
      ],
    };
    rpc.rows[2]['err'] = 'BlockhashNotFound';
    rpc.rows[3].addAll({
      'confirmationStatus': null,
      'err': {
        'InsufficientFundsForRent': {'account_index': 1},
      },
    });
    final entries = (await fetch(TransactionHistoryWindowRequest.latest()))
        .entries;
    expect(entries[0].slot, Slot(1));
    expect(
      entries[0].blockTime,
      BlockTime(DateTime.utc(2023, 11, 14, 22, 13, 20)),
    );
    expect(entries[0].blockTime!.value.isUtc, isTrue);
    expect(entries[0].memos, const [TransactionMemo('memo')]);
    expect(entries[0].transactionIndex, TransactionIndex(0));
    expect(
      entries[0].confirmationStatus,
      TransactionConfirmationStatus.confirmed,
    );
    expect(entries[0].err, isNull);
    expect(
      entries[1].err,
      TransactionExecutionError.instruction(
        instructionIndex: InstructionIndex(2),
        kind: 'Custom',
        customCode: CustomProgramErrorCode(6000),
      ),
    );
    expect(
      entries[2].err,
      const TransactionExecutionError.transaction('BlockhashNotFound'),
    );
    expect(
      entries[3].err,
      const TransactionExecutionError.transaction(
        'InsufficientFundsForRent',
        detailsJson: '{"account_index":1}',
      ),
    );
    expect(entries[3].blockTime, isNull);
    expect(entries[3].transactionIndex, isNull);
    expect(entries[3].confirmationStatus, isNull);
  });

  test('invalid wire entries surface a typed reader failure', () async {
    rpc.prepend(1, 1);
    rpc.rows.single['signature'] = 'あ';
    await expectLater(
      fetch(TransactionHistoryWindowRequest.latest()),
      throwsA(isA<TransactionHistoryReadFailed>()),
    );
  });

  test('invalid history values retain their domain-specific failure at the RPC boundary', () async {
    rpc.prepend(1, 1);
    final valid = Map.of(rpc.rows.single);
    final cases = [
      ('slot', -1, isA<SlotOutOfRange>()),
      ('memo', 1, isA<JsonRpcInvalidResponse>()),
      ('blockTime', 8640000000001, isA<BlockTimeOutOfRange>()),
      ('transactionIndex', 0x100000000, isA<TransactionIndexOutOfRange>()),
      (
        'err',
        {
          'InstructionError': [256, 'InvalidArgument'],
        },
        isA<InstructionIndexOutOfRange>(),
      ),
      (
        'err',
        {
          'InstructionError': [
            0,
            {'Custom': -1},
          ],
        },
        isA<CustomProgramErrorCodeOutOfRange>(),
      ),
      (
        'err',
        {
          'InstructionError': [
            0,
            {'Custom': '6'},
          ],
        },
        isA<JsonRpcInvalidResponse>(),
      ),
    ];
    for (final (field, value, cause) in cases) {
      rpc.rows[0] = {...valid, field: value};
      await expectLater(
        fetch(const TransactionHistoryWindowRequest.latest()),
        throwsA(
          isA<TransactionHistoryReadFailed>().having(
            (error) => error.cause,
            'cause',
            cause,
          ),
        ),
      );
    }
  });

  test('splits memos at UTF-8 byte boundaries in instruction order', () async {
    rpc.prepend(1, 4);
    rpc.rows[0]['memo'] = '[12] 支払い済; [4] 🧾; [8] a; [1] b; [0] ; [4] 🧾';
    rpc.rows[1]['memo'] = '[7]  A\r\nあ';
    rpc.rows[2]['memo'] = '[4] \uFEFFX';
    rpc.rows[3]['memo'] = null;
    final page = await fetch(const TransactionHistoryWindowRequest.latest());
    expect(page.entries[0].memos, const [
      TransactionMemo('支払い済'),
      TransactionMemo('🧾'),
      TransactionMemo('a; [1] b'),
      TransactionMemo(''),
      TransactionMemo('🧾'),
    ]);
    expect(page.entries[1].memos, const [TransactionMemo(' A\r\nあ')]);
    expect(page.entries[2].memos, const [TransactionMemo('\uFEFFX')]);
    expect(page.entries[3].memos, isEmpty);
  });

  test(
    'keeps the original text when memo framing is missing or incomplete',
    () async {
      const values = [
        'memo; [3] two',
        '[1] あ',
        '[1] a; [4] two',
        '[1] a; ',
        '[1] a extra',
        '[9999999999999999999999] text',
        '[note] text',
      ];
      rpc.prepend(1, values.length);
      for (final (i, value) in values.indexed) {
        rpc.rows[i]['memo'] = value;
      }
      final page = await fetch(const TransactionHistoryWindowRequest.latest());
      expect(page.entries.map((entry) => entry.memos.single.value), values);
    },
  );

  test('a present empty memo is distinct from an absent memo', () async {
    rpc.prepend(1, 2);
    rpc.rows.first['memo'] = '';
    final page = await fetch(const TransactionHistoryWindowRequest.latest());
    expect(page.entries.first.memos, const [TransactionMemo('')]);
    expect(page.entries.last.memos, isEmpty);
  });

  test(
    'watch bridges 80 missed signatures in one snapshot and keeps the old tail',
    () async {
      rpc.prepend(1, 40);
      final values = watch(
        TransactionHistoryWindowRequest.latest(
          limit: TransactionHistoryWindowLimit(30),
        ),
      );
      expect(await values.moveNext(), isTrue);
      final oldest = values.current.endCursor;
      expect(oldest, signature(11));
      expect(rpc.subscriptionRequest['method'], 'logsSubscribe');
      expect(rpc.subscriptionRequest['params'], [
        {
          'mentions': [rpc.address.toBase58()],
        },
        {'commitment': 'confirmed'},
      ]);
      rpc.prepend(41, 120);
      rpc.reconnect();
      expect(await values.moveNext(), isTrue);
      expect(signatures(values.current), [
        for (var i = 120; i >= 11; i--) signature(i),
      ]);
      expect(values.current.endCursor, oldest);
      expect(values.current.hasOlder, isTrue);
      await fetch(TransactionHistoryWindowRequest.olderThan(oldest!));
      expect(rpc.subscriptionCount, 1);
      rpc.prepend(121, 121);
      rpc.notify(31);
      expect(await values.moveNext(), isTrue);
      expect(values.current.startCursor, signature(121));
      expect(values.current.entries.length, 111);
      expect(rpc.requests.last['minContextSlot'], 31);
      expect(rpc.requests.last['commitment'], 'confirmed');
      await values.cancel();
      expect(rpc.cancelled, isTrue);
    },
  );

  test(
    'a WebSocket reconnect and log notification refresh the HTTP history',
    () async {
      rpc.prepend(1, 3);
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final firstSocket = Completer<WebSocket>();
      final secondSocket = Completer<WebSocket>();
      server.transform(WebSocketTransformer()).listen((socket) async {
        final messages = StreamIterator(socket);
        try {
          if (!await messages.moveNext()) return;
          final request =
              jsonDecode(messages.current as String) as Map<String, dynamic>;
          expect(request['method'], 'logsSubscribe');
          final first = !firstSocket.isCompleted;
          if (!first) rpc.prepend(4, 7);
          socket.add(
            jsonEncode({'jsonrpc': '2.0', 'id': request['id'], 'result': 1}),
          );
          (first ? firstSocket : secondSocket).complete(socket);
          await messages.moveNext();
        } finally {
          await messages.cancel();
          await socket.close();
        }
      });
      reader = JsonRpcTransactionHistoryReader(
        client: rpc.client,
        webSocketClient: JsonRpcWebSocketClient(
          Uri.parse('ws://127.0.0.1:${server.port}'),
          deserializer: const RustJsonDeserializer(),
          config: const JsonRpcWebSocketClientConfig(
            reconnectInterval: Duration(milliseconds: 5),
          ),
        ),
        config: const JsonRpcTransactionHistoryReaderConfig(
          refreshInterval: Duration(days: 1),
        ),
      );
      final values = watch(
        TransactionHistoryWindowRequest.latest(
          limit: TransactionHistoryWindowLimit(2),
        ),
      );
      expect(await values.moveNext(), isTrue);
      expect(signatures(values.current), [signature(3), signature(2)]);
      await (await firstSocket.future).close();
      expect(await values.moveNext(), isTrue);
      expect(signatures(values.current), [
        for (var i = 7; i >= 2; i--) signature(i),
      ]);
      rpc.prepend(8, 8);
      (await secondSocket.future).add(
        jsonEncode({
          'jsonrpc': '2.0',
          'method': 'logsNotification',
          'params': {
            'subscription': 1,
            'result': {
              'context': {'slot': 2},
              'value': {
                'signature': signature(8).toBase58(),
                'err': null,
                'logs': [],
              },
            },
          },
        }),
      );
      expect(await values.moveNext(), isTrue);
      expect(values.current.startCursor, signature(8));
      expect(values.current.endCursor, signature(2));
      expect(rpc.requests.last['minContextSlot'], 2);
    },
  );

  test('an empty watch receives its first entry through polling', () async {
    reader = rpc.reader(refreshInterval: const Duration(milliseconds: 10));
    final values = watch(TransactionHistoryWindowRequest.latest());
    expect(await values.moveNext(), isTrue);
    expect(values.current.entries, isEmpty);
    rpc.prepend(1, 1);
    expect(await values.moveNext(), isTrue);
    expect(values.current.startCursor, signature(1));
  });

  test(
    'a refresh updates confirmed entries and drops orphaned signatures',
    () async {
      rpc.prepend(1, 3);
      rpc.rows[0]['confirmationStatus'] = 'confirmed';
      rpc.rows[1]['confirmationStatus'] = 'confirmed';
      final values = watch(TransactionHistoryWindowRequest.latest());
      expect(await values.moveNext(), isTrue);
      rpc.rows.removeAt(1);
      rpc.rows.first['confirmationStatus'] = 'finalized';
      rpc.notify(1);
      expect(await values.moveNext(), isTrue);
      expect(signatures(values.current), [signature(3), signature(1)]);
      expect(
        values.current.entries.first.confirmationStatus,
        TransactionConfirmationStatus.finalized,
      );
    },
  );

  test('a failed catch-up is retried from the last complete snapshot and equal recovery is emitted', () async {
    rpc.prepend(1, 5);
    final stream = reader.watchByAddress(
      rpc.address,
      window: TransactionHistoryWindowRequest.latest(
        limit: TransactionHistoryWindowLimit(2),
      ),
    );
    final values = StreamIterator(
      stream.transform(
        StreamTransformer<TransactionHistoryWindow, Object>.fromHandlers(
          handleData: (value, sink) => sink.add(value),
          handleError: (Object error, StackTrace stack, sink) =>
              sink.add(error),
        ),
      ),
    );
    addTearDown(values.cancel);
    expect(await values.moveNext(), isTrue);
    final first = values.current;
    rpc.fail = (_) => true;
    rpc.reconnect();
    expect(await values.moveNext(), isTrue);
    expect(values.current, isA<TransactionHistoryReadFailed>());
    rpc.fail = null;
    rpc.reconnect();
    expect(await values.moveNext(), isTrue);
    expect(values.current, first);

    rpc.prepend(6, 12);
    rpc.fail = (options) => options.containsKey('before');
    rpc.notify(3);
    expect(await values.moveNext(), isTrue);
    expect(values.current, isA<TransactionHistoryReadFailed>());
    rpc.fail = null;
    rpc.reconnect();
    expect(await values.moveNext(), isTrue);
    expect(signatures(values.current as TransactionHistoryWindow), [
      for (var i = 12; i >= 4; i--) signature(i),
    ]);
  });

  test(
    'an older watch refreshes the same page when the head changes',
    () async {
      rpc.prepend(1, 4);
      final older = watch(
        TransactionHistoryWindowRequest.olderThan(
          signature(4),
          limit: TransactionHistoryWindowLimit(2),
        ),
      );
      expect(await older.moveNext(), isTrue);
      expect(signatures(older.current), [signature(3), signature(2)]);
      rpc.rows[1]['memo'] = '[7] updated; [3] two';
      rpc.prepend(5, 6);
      rpc.notify(2);
      expect(await older.moveNext(), isTrue);
      expect(signatures(older.current), [signature(3), signature(2)]);
      expect(
        older.current.entries.first.memos,
        const [TransactionMemo('updated'), TransactionMemo('two')],
      );
    },
  );

  test(
    'a newer watch grows up to the nearest page on the newer side',
    () async {
      rpc.prepend(1, 4);
      final newer = watch(
        TransactionHistoryWindowRequest.newerThan(
          signature(3),
          limit: TransactionHistoryWindowLimit(2),
        ),
      );
      expect(await newer.moveNext(), isTrue);
      expect(signatures(newer.current), [signature(4)]);
      rpc.prepend(5, 6);
      rpc.notify(2);
      expect(await newer.moveNext(), isTrue);
      expect(signatures(newer.current), [signature(5), signature(4)]);
      expect(newer.current.hasNewer, isTrue);
    },
  );

  test('a missing finalized overlap reports a gap and can recover on the next refresh', () async {
    rpc.prepend(1, 3);
    final results = StreamController<Object>();
    final subscription = reader
        .watchByAddress(
          rpc.address,
          window: TransactionHistoryWindowRequest.latest(),
        )
        .listen(
          results.add,
          onError: (Object error, StackTrace _) => results.add(error),
        );
    final events = StreamIterator(results.stream);
    addTearDown(() async {
      await subscription.cancel();
      await events.cancel();
      await results.close();
    });
    expect(await events.moveNext(), isTrue);
    final first = events.current;
    final missing = rpc.rows.removeAt(0);
    rpc.reconnect();
    expect(await events.moveNext(), isTrue);
    expect(events.current, isA<TransactionHistoryCursorUnavailable>());
    rpc.rows.insert(0, missing);
    rpc.reconnect();
    expect(await events.moveNext(), isTrue);
    expect(events.current, first);
  });

  test('cancelling during a backfill stops further HTTP pages and the log subscription', () async {
    rpc.prepend(1, 5);
    final values = watch(
      TransactionHistoryWindowRequest.latest(
        limit: TransactionHistoryWindowLimit(2),
      ),
    );
    expect(await values.moveNext(), isTrue);
    final started = Completer<void>();
    final release = Completer<void>();
    final returned = Completer<void>();
    rpc.beforeResponse = (_) async {
      started.complete();
      await release.future;
      returned.complete();
    };
    rpc.prepend(6, 12);
    rpc.notify(3);
    await started.future;
    await values.cancel();
    release.complete();
    await returned.future;
    await Future<void>.delayed(Duration.zero);
    expect(rpc.requests.length, 2);
    expect(rpc.cancelled, isTrue);
  });
}
