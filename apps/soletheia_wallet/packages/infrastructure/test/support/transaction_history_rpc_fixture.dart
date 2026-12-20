import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/transaction.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:infrastructure/rust.dart';

class TransactionHistoryRpcFixture extends JsonRpcWebSocketClient {
  TransactionHistoryRpcFixture()
    : super(
        Uri.parse('ws://localhost'),
        deserializer: const RustJsonDeserializer(),
      );

  final address = AccountAddress(Uint8List(32));
  final rows = <Map<String, Object?>>[];
  final requests = <Map<String, dynamic>>[];
  int subscriptionCount = 0;
  bool cancelled = false;
  late Map<String, Object?> subscriptionRequest;
  late void Function(int slot) notify;
  late void Function() reconnect;
  Future<void> Function(Map<String, dynamic> options)? beforeResponse;
  bool Function(Map<String, dynamic> options)? fail;

  late final client = JsonRpcClient(
    Uri.parse('http://localhost'),
    deserializer: const RustJsonDeserializer(),
    client: MockClient((request) async {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final params = body['params'] as List<dynamic>;
      if (body['method'] != 'getSignaturesForAddress' ||
          params.first != address.toBase58()) {
        throw StateError('Unexpected request: $body');
      }
      final options = params.last as Map<String, dynamic>;
      requests.add(options);
      await beforeResponse?.call(options);
      if (fail?.call(options) ?? false) return http.Response('', 503);
      final before = options['before'];
      final offset = before == null
          ? 0
          : rows.indexWhere((row) => row['signature'] == before) + 1;
      final result = before != null && offset == 0
          ? []
          : rows
                .skip(offset)
                .takeWhile((row) => row['signature'] != options['until'])
                .take(options['limit'] as int)
                .toList();
      return http.Response(
        jsonEncode({'jsonrpc': '2.0', 'id': body['id'], 'result': result}),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }),
  );

  JsonRpcTransactionHistoryReader reader({
    Duration refreshInterval = const Duration(days: 1),
  }) {
    return JsonRpcTransactionHistoryReader(
      client: client,
      webSocketClient: this,
      config: JsonRpcTransactionHistoryReaderConfig(
        refreshInterval: refreshInterval,
      ),
    );
  }

  static TransactionSignature signature(int n) {
    final bytes = Uint8List(TransactionSignature.byteLength);
    ByteData.sublistView(bytes).setUint32(bytes.length - 4, n);
    return TransactionSignature(bytes);
  }

  void prepend(int oldest, int newest) {
    rows.insertAll(0, [
      for (var i = newest; i >= oldest; i--)
        {
          'signature': signature(i).toBase58(),
          'slot': i ~/ 4,
          'err': null,
          'confirmationStatus': 'finalized',
        },
    ]);
  }

  @override
  Stream<JsonRpcSubscriptionEvent<K, T>> subscribe<K extends Object, T>(
    Map<K, JsonRpcSubscription<T>> requests,
  ) {
    subscriptionCount++;
    final entry = requests.entries.single;
    subscriptionRequest = entry.value.toJson('subscription');
    final controller = StreamController<JsonRpcSubscriptionEvent<K, T>>(
      onCancel: () {
        cancelled = true;
      },
    );
    reconnect = () => controller.add(JsonRpcSubscriptionsReady<K, T>());
    notify = (slot) {
      final result = entry.value.decodeNotification({
        'context': {'slot': slot},
      });
      controller.add(JsonRpcNotification(entry.key, result));
    };
    return controller.stream;
  }
}
