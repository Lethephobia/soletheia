import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/pmp.dart';
import 'package:infrastructure/rust.dart';
import 'package:test/test.dart';

import '../../support/account_rpc_fixture.dart';

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  const pmp = 'ProgM6JCCvbYkfKqJYHePx4xxSUSqJp7rh8Lyv7nk7S';
  final memo = AccountAddress.fromBase58(
    'MemoSq4gqABAXKb96qnH8TysNcWxMyWCqXgDLGmfcHr',
  );
  final legacyMemo = AccountAddress.fromBase58(
    'Memo4c2pN8afCj432Lb7RMVKi9PbQnnW7ewFFaV3oAH',
  );
  // Published canonical security PDA of this Memo program on Mainnet.
  const pda = '4vUBNhsYPKFTsckdTrJq3BUtjsLdZpGoiD5asrBwY7Nj';
  final authority = AccountAddress(Uint8List(32)..first = 9);
  late AccountRpcFixture rpc;
  late http.Client documents;
  PmpProgramMetadataReader reader({
    Duration interval = const Duration(days: 1),
  }) {
    return PmpProgramMetadataReader(
      metadataAddressDeriver: const RustMetadataAddressDeriver(),
      client: rpc.client,
      webSocketClient: rpc,
      httpClient: documents,
      config: PmpProgramMetadataReaderConfig(refreshInterval: interval),
    );
  }

  Uint8List record(
    List<int> payload, {
    int source = 0,
    int compression = 0,
    AccountAddress? program,
    AccountAddress? authority,
  }) {
    final bytes = Uint8List(96 + payload.length)
      ..[0] = 2
      ..setAll(1, (program ?? legacyMemo).bytes)
      ..[65] = 1
      ..[66] = 1
      ..setAll(67, utf8.encode('security'))
      ..[83] = 1
      ..[84] = compression
      ..[85] = 1
      ..[86] = source
      ..setAll(96, payload);
    if (authority != null) bytes.setAll(33, authority.bytes);
    ByteData.sublistView(bytes).setUint32(87, payload.length, Endian.little);
    return bytes;
  }

  setUp(() {
    rpc = AccountRpcFixture();
    documents = MockClient(
      (request) async => throw StateError('Unexpected URL request'),
    );
  });

  test(
    'batches unpublished PDAs, watches later registration, updates and removal',
    () async {
      final iterator = StreamIterator(reader().watchMany({legacyMemo, memo}));
      addTearDown(iterator.cancel);
      expect(await iterator.moveNext(), isTrue);
      expect(iterator.current, isEmpty);
      expect(rpc.subscriptions, hasLength(2));
      expect(rpc.subscriptions, contains(pda));
      expect(rpc.requests.single.params.first, hasLength(2));
      final other = rpc.subscriptions.singleWhere((key) => key != pda);
      final doc = utf8.encode(
        jsonEncode({
          'name': 'Memo',
          'logo': 'https://example.com/logo.png',
          'project_url': 'https://example.com',
          'source_code': 'https://example.com/git',
          'contacts': ['email:one@example.com'],
          'description': 'Program',
          'version': '1.0',
        }),
      );
      rpc.setAccount(
        pda,
        pmp,
        record(zlib.encode(doc), compression: 2, authority: authority),
      );
      rpc.setAccount(other, pmp, record(doc)); // Wrong program in header.
      rpc.reconnect();
      expect(await iterator.moveNext(), isTrue);
      expect(iterator.current.keys, [legacyMemo]);
      final meta = iterator.current[legacyMemo]!;
      expect(meta.authority, authority);
      expect(meta.mutable, isTrue);
      expect(meta.address.toBase58(), pda);
      expect(meta.name?.value, 'Memo');
      expect(meta.contacts, ['email:one@example.com']);
      expect(meta.logo?.value.host, 'example.com');
      expect(meta.sourceCode?.value.path, '/git');
      expect(meta.projectUrl?.value.host, 'example.com');
      rpc.setAccount(
        pda,
        pmp,
        record(gzip.encode(utf8.encode('{"name":"Updated"}')), compression: 1),
      );
      rpc.notify(pda, 32);
      expect(await iterator.moveNext(), isTrue);
      expect(iterator.current[legacyMemo]?.name?.value, 'Updated');
      expect(iterator.current[legacyMemo]?.authority, isNull);
      expect(rpc.requests.last.params.first, [pda]);
      rpc.accounts.remove(pda);
      rpc.notify(pda, 33);
      expect(await iterator.moveNext(), isTrue);
      expect(iterator.current, isEmpty);
      await iterator.cancel();
      expect(rpc.subscriptions, isEmpty);
    },
  );

  test('follows external account slices, pointer changes and initially absent targets', () async {
    final first = AccountAddress(Uint8List(32)..first = 31);
    final second = AccountAddress(Uint8List(32)..first = 32);
    final doc = utf8.encode('{"name":"A"}');
    Uint8List pointer(AccountAddress target) {
      final ref = Uint8List(40)..setAll(0, target.bytes);
      ByteData.sublistView(ref)
        ..setUint32(32, 1, Endian.little)
        ..setUint32(36, doc.length, Endian.little);
      return record(ref, source: 2);
    }

    rpc.setAccount(pda, pmp, pointer(first));
    final iterator = StreamIterator(reader().watchMany({legacyMemo}));
    addTearDown(iterator.cancel);
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current, isEmpty);
    expect(rpc.subscriptions, {pda, first.toBase58()});
    rpc.setAccount(first.toBase58(), pmp, [0, ...doc, 0]);
    rpc.notify(first.toBase58(), 42);
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current[legacyMemo]?.name?.value, 'A');
    rpc.setAccount(pda, pmp, pointer(second));
    rpc.setAccount(second.toBase58(), pmp, [
      0,
      ...utf8.encode('{"name":"B"}'),
      0,
    ]);
    rpc.notify(pda, 43);
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current[legacyMemo]?.name?.value, 'B');
    expect(rpc.subscriptions, {pda, second.toBase58()});
  });

  test(
    'revalidates URL content without a chain notification and handles HTTP 304',
    () async {
      final requests = <http.Request>[];
      var content = 'First';
      documents = MockClient((request) async {
        requests.add(request);
        if (request.headers['if-none-match'] == '"$content"') {
          return http.Response('', 304);
        }
        return http.Response(
          jsonEncode({'name': content}),
          200,
          headers: {'etag': '"$content"'},
        );
      });
      rpc.setAccount(
        pda,
        pmp,
        record(utf8.encode('https://example.com/security.json'), source: 1),
      );
      final iterator = StreamIterator(
        reader(interval: const Duration(milliseconds: 20))
            .watchMany({legacyMemo}),
      );
      addTearDown(iterator.cancel);
      expect(await iterator.moveNext(), isTrue);
      expect(iterator.current[legacyMemo]?.name?.value, 'First');
      // Wait for a conditional refresh before changing the remote document.
      while (requests.length < 2) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      expect(requests[1].headers['if-none-match'], '"First"');
      content = 'Second';
      expect(await iterator.moveNext(), isTrue);
      expect(iterator.current[legacyMemo]?.name?.value, 'Second');
    },
  );

  test('respects RPC batch limits and returns the same success after an RPC failure', () async {
    final programs = {
      for (var i = 0; i < 101; i++) AccountAddress(Uint8List(32)..first = i),
    };
    final events = reader()
        .watchMany(programs)
        .transform(
          StreamTransformer<
            Map<AccountAddress, ProgramMetadata>,
            Object
          >.fromHandlers(
            handleData: (value, sink) => sink.add(value),
            handleError: (Object error, StackTrace stack, sink) =>
                sink.add(error),
          ),
        );
    final iterator = StreamIterator(events);
    addTearDown(iterator.cancel);
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current, isEmpty);
    expect(rpc.requests.map((r) => (r.params.first as List).length), [100, 1]);
    rpc.status = 503;
    rpc.reconnect();
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current, isA<ProgramMetadataReadFailed>());
    rpc.status = 200;
    rpc.notify(rpc.subscriptions.first, 99);
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current, isEmpty);
    expect(rpc.requests.last.params.last['minContextSlot'], 100);
  });

  test(
    'a missing URL or malformed document leaves other metadata available',
    () async {
      documents = MockClient((request) async => http.Response('', 404));
      final iterator = StreamIterator(reader().watchMany({legacyMemo, memo}));
      addTearDown(iterator.cancel);
      expect(await iterator.moveNext(), isTrue);
      final other = rpc.subscriptions.singleWhere((address) => address != pda);
      final doc = record(
        utf8.encode('{"name":"Healthy","contacts":"email:a, link:b"}'),
        program: memo,
      );
      rpc.setAccount(other, pmp, doc);
      rpc.setAccount(
        pda,
        pmp,
        record(utf8.encode('https://example.com/gone'), source: 1),
      );
      rpc.reconnect();
      expect(await iterator.moveNext(), isTrue);
      expect(iterator.current.keys, [memo]);
      expect(iterator.current[memo]?.contacts, ['email:a', 'link:b']);
      rpc.setAccount(
        other,
        pmp,
        record(utf8.encode('{"name":"Updated"}'), program: memo),
      );
      rpc.setAccount(pda, pmp, record([0, 1, 2, 3], compression: 2));
      rpc.reconnect();
      expect(await iterator.moveNext(), isTrue);
      expect(iterator.current.keys, [memo]);
      expect(iterator.current[memo]?.name?.value, 'Updated');
    },
  );

  test('empty input finishes without RPC or WebSocket traffic', () async {
    expect(await reader().watchMany({}).single, isEmpty);
    expect(rpc.requests, isEmpty);
    expect(rpc.subscriptions, isEmpty);
  });
}
