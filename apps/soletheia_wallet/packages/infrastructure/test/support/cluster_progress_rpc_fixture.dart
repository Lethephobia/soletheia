import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:infrastructure/rust.dart';
import 'package:infrastructure/src/json_rpc/json_rpc_value_encoder.dart';

class ClusterProgressRpcFixture extends JsonRpcWebSocketClient {
  ClusterProgressRpcFixture()
    : super(
        Uri.parse('ws://localhost'),
        deserializer: const RustJsonDeserializer(),
      );

  final requests = <Map<String, dynamic>>[];
  final epochInfo = <String, Object?>{
    'absoluteSlot': 62,
    'epoch': 1,
    'slotIndex': 30,
    'slotsInEpoch': 32,
    'blockHeight': BigInt.one << 63,
    'transactionCount': (BigInt.one << 64) - BigInt.one,
  };
  final schedule = {
    'slotsPerEpoch': 32,
    'leaderScheduleSlotOffset': 8,
    'warmup': false,
    'firstNormalEpoch': 0,
    'firstNormalSlot': 0,
  };
  List<String>? leaderResponse;
  String? failingMethod;
  Future<void> Function(String method)? beforeResponse;
  bool listening = false;
  late Map<String, Object?> subscriptionRequest;
  late void Function(int slot) notify;
  late void Function() reconnect;

  Iterable<String> get methods =>
      requests.map((request) => request['method'] as String);

  static AccountAddress leader(int slot) {
    return AccountAddress(Uint8List(32)..last = slot % 256);
  }

  late final client = JsonRpcClient(
    Uri.parse('http://localhost'),
    deserializer: const RustJsonDeserializer(),
    client: MockClient((request) async {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      requests.add(body);
      final method = body['method'] as String;
      await beforeResponse?.call(method);
      if (method == failingMethod) return http.Response('', 503);
      final params = body['params'] as List<dynamic>;
      final result = switch (method) {
        'getEpochInfo' => epochInfo,
        'getEpochSchedule' => schedule,
        'getSlotLeaders' =>
          leaderResponse ??
              [
                for (var i = 0; i < (params.last as int); i++)
                  leader((params.first as int) + i).toBase58(),
              ],
        _ => throw StateError('Unexpected method: $method'),
      };
      return http.Response(
        JsonRpcValueEncoder.encode({
          'jsonrpc': '2.0',
          'id': body['id'],
          'result': result,
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }),
  );

  JsonRpcClusterProgressReader reader({
    Duration refreshInterval = const Duration(days: 1),
  }) {
    return JsonRpcClusterProgressReader(
      client: client,
      webSocketClient: this,
      config: JsonRpcClusterProgressReaderConfig(
        leaderWindowSize: 4,
        refreshInterval: refreshInterval,
      ),
    );
  }

  @override
  Stream<JsonRpcSubscriptionEvent<K, T>> subscribe<K extends Object, T>(
    Map<K, JsonRpcSubscription<T>> requests,
  ) {
    final entry = requests.entries.single;
    subscriptionRequest = entry.value.toJson('slot');
    final controller = StreamController<JsonRpcSubscriptionEvent<K, T>>(
      onListen: () => listening = true,
      onCancel: () => listening = false,
    );
    reconnect = () => controller.add(JsonRpcSubscriptionsReady<K, T>());
    notify = (slot) {
      final notification = entry.value.decodeNotification({
        'slot': slot,
        'parent': slot - 1,
        'root': slot - 32,
      });
      controller.add(JsonRpcNotification(entry.key, notification));
    };
    return controller.stream;
  }
}
