import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:test/test.dart';

class _Socket extends JsonRpcWebSocketClient {
  _Socket() : super(Uri.parse('ws://localhost'));

  Set<String> addresses = {};
  late void Function(String) notify;
  bool subscribed = false;
  @override
  Stream<JsonRpcSubscriptionEvent<K, T>> subscribe<K extends Object, T>(
    Map<K, JsonRpcSubscription<T>> requests,
  ) {
    addresses = requests.keys.cast<String>().toSet();
    final events = StreamController<JsonRpcSubscriptionEvent<K, T>>(
      onCancel: () {
        subscribed = false;
      },
    );
    subscribed = true;
    notify = (address) {
      final key = requests.keys.firstWhere((key) => key == address);
      final slot = requests[key]!.decodeNotification({
        'context': {'slot': 12},
      });
      events.add(JsonRpcNotification(key, slot));
    };
    return events.stream;
  }
}

void main() {
  const program = 'TokenzQdBNbLqP5VEhdkAS6EPFLC1PHnBqCXEpPxuEb';
  const metaplex = 'metaqbxxUerdq28cj1RbAWkYQm3ybzjb6a8bt518x1s';
  final mint = MintAccountAddress(AccountAddress(Uint8List(32)));
  final mintAddress = base58.encode(mint.value.bytes);
  final external = Uint8List.fromList(List.filled(32, 7));
  final other = Uint8List.fromList(List.filled(32, 8));
  List<int> string(String text) {
    final encoded = utf8.encode(text);
    return [encoded.length, 0, 0, 0, ...encoded];
  }

  List<int> fields(String name) {
    return [
      ...string(name),
      ...string('T'),
      ...string('https://example.com/token.json'),
    ];
  }

  Map<String, Object> account(String owner, List<int> bytes) {
    return {
      'owner': owner,
      'data': [base64Encode(bytes), 'base64'],
    };
  }

  List<int> metadata(String name) {
    return [...Uint8List(32), ...mint.value.bytes, ...fields(name), 0, 0, 0, 0];
  }

  Map<String, Object> mintAccount(Uint8List pointer, {String? inline}) {
    final bytes = metadata(inline ?? '');
    return account(program, [
      ...Uint8List(165),
      1,
      18,
      0,
      64,
      0,
      ...Uint8List(32),
      ...pointer,
      if (inline != null) ...[19, 0, bytes.length, 0, ...bytes],
    ]);
  }

  test('batches mint and PDA, follows pointer changes, validates mint and falls back', () async {
    // A nonzero mint distinguishes a self pointer from a null optional pubkey.
    final self = MintAccountAddress(AccountAddress(other));
    final selfAddress = base58.encode(other);
    final records = <String, Map<String, Object>>{
      mintAddress: mintAccount(external),
    };
    final requests = <List<String>>[];
    final externalAddress = base58.encode(external);
    final payload = metadata('External');
    records[externalAddress] = account('OtherProgram', [
      112,
      132,
      90,
      90,
      11,
      88,
      157,
      87,
      payload.length,
      0,
      0,
      0,
      ...payload,
    ]);
    final inline = metadata('Inline');
    inline.setRange(32, 64, other);
    records[selfAddress] = account(program, [
      ...Uint8List(165),
      1,
      18,
      0,
      64,
      0,
      ...Uint8List(32),
      ...other,
      19,
      0,
      inline.length,
      0,
      ...inline,
    ]);
    final socket = _Socket();
    final client = MockClient((request) async {
      final rpc = jsonDecode(request.body) as Map;
      expect(rpc['method'], 'getMultipleAccounts');
      final addresses = List<String>.from(rpc['params'][0] as List);
      requests.add(addresses);
      return http.Response(
        jsonEncode({
          'jsonrpc': '2.0',
          'id': rpc['id'],
          'result': {
            'value': [
              for (final address in addresses)
                records[address] ??
                    account(metaplex, [
                      4,
                      ...Uint8List(32),
                      ...mint.value.bytes,
                      ...fields('Fallback\u0000'),
                    ]),
            ],
          },
        }),
        200,
      );
    });
    final reader = JsonRpcTokenMetadataReader(
      client: JsonRpcClient(Uri.parse('http://localhost'), client: client),
      webSocketClient: socket,
    );
    final stream = StreamIterator(reader.watch({mint, self}));
    addTearDown(stream.cancel);
    expect(await stream.moveNext(), isTrue);
    expect(stream.current[mint]?.name.value, 'External');
    expect(stream.current[self]?.name.value, 'Inline');
    expect(stream.current[mint]?.source, TokenMetadataSource.external);
    expect(
      stream.current[self]?.source,
      TokenMetadataSource.token2022Extension,
    );
    expect(requests.first.length, 4);
    expect(requests.last, [externalAddress]);
    records[mintAddress] = mintAccount(other);
    socket.notify(mintAddress);
    expect(await stream.moveNext(), isTrue);
    expect(
      stream.current[mint]?.name.value,
      'Fallback',
    ); // Pointer data belongs to another mint.
    expect(stream.current[mint]?.source, TokenMetadataSource.metaplex);
    expect(socket.addresses, isNot(contains(externalAddress)));
    expect(requests.last, [mintAddress]);
    await stream.cancel();
    expect(socket.subscribed, isFalse);
  });

  test('splits over 100 addresses and omits mints without metadata', () async {
    final requests = <int>[];
    final client = MockClient((request) async {
      final rpc = jsonDecode(request.body) as Map;
      final count = (rpc['params'][0] as List).length;
      requests.add(count);
      return http.Response(
        jsonEncode({
          'jsonrpc': '2.0',
          'id': rpc['id'],
          'result': {'value': List<Object?>.filled(count, null)},
        }),
        200,
      );
    });
    final reader = JsonRpcTokenMetadataReader(
      client: JsonRpcClient(Uri.parse('http://localhost'), client: client),
      webSocketClient: _Socket(),
    );
    expect(await reader.watch({}).first, isEmpty);
    expect(requests, isEmpty);
    final mints = {
      for (var i = 0; i < 51; i++)
        MintAccountAddress(AccountAddress(Uint8List(32)..first = i)),
    };
    expect(await reader.watch(mints).first, isEmpty);
    expect(requests, [100, 2]);
  });
}
