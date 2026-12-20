import 'dart:convert';
import 'dart:io';

import 'package:infrastructure/json_rpc.dart';
import 'package:infrastructure/rust.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  test(
    'buffers early notifications and preserves u64 in text and binary frames',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        final socket = await WebSocketTransformer.upgrade(request);
        var id = 0;
        socket.listen((message) {
          id++;
          final body = jsonDecode(message as String) as Map<String, dynamic>;
          socket.add(
            jsonEncode({'jsonrpc': '2.0', 'id': body['id'], 'result': id}),
          );
          final notification =
              '{"jsonrpc":"2.0","method":"accountNotification","params":{"subscription":$id,"result":18446744073709551615}}';
          socket.add(id == 1 ? notification : utf8.encode(notification));
        }, onDone: socket.close);
      });
      final client = JsonRpcWebSocketClient(
        Uri.parse('ws://127.0.0.1:${server.port}'),
        deserializer: const RustJsonDeserializer(),
      );
      final events = await client
          .subscribe({'a': const _Subscription(), 'b': const _Subscription()})
          .take(3)
          .toList();
      expect(events.first, isA<JsonRpcSubscriptionsReady<String, BigInt>>());
      final notifications = events
          .skip(1)
          .cast<JsonRpcNotification<String, BigInt>>();
      expect(notifications.map((n) => n.key), ['a', 'b']);
      expect(
        notifications.map((n) => n.result),
        everyElement((BigInt.one << 64) - BigInt.one),
      );
    },
  );
}

class _Subscription extends JsonRpcSubscription<BigInt> {
  const _Subscription() : super('accountSubscribe');

  @override
  BigInt decodeNotification(Object? json) {
    return json as BigInt;
  }
}
