import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:infrastructure/rust.dart';
import 'package:infrastructure/src/json_rpc/json_rpc_value_encoder.dart';

class AccountRpcFixture extends JsonRpcWebSocketClient {
  AccountRpcFixture()
    : super(
        Uri.parse('ws://localhost'),
        deserializer: const RustJsonDeserializer(),
      );

  final accounts = <String, Map<String, Object>>{};
  final requests = <({String method, List<dynamic> params})>[];
  Set<String> subscriptions = {};
  late void Function(String, int) notify;
  late void Function() reconnect;
  int contextSlot = 100;
  int status = 200;
  String? slotLeader;
  Map<String, Object?>? simulation;

  late final client = JsonRpcClient(
    Uri.parse('http://localhost'),
    deserializer: const RustJsonDeserializer(),
    client: MockClient((request) async {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final params = body['params'] as List<dynamic>;
      final method = body['method'] as String;
      requests.add((method: method, params: params));
      if (status != 200) return http.Response('', status);
      final Object? result;
      if (method == 'getSlotLeader') {
        result = slotLeader;
      } else {
        final value = switch (method) {
          'simulateTransaction' => simulation,
          'getAccountInfo' => accounts[params.first],
          'getMultipleAccounts' => [
            for (final address in params.first as List<dynamic>)
              accounts[address],
          ],
          _ => throw StateError(method),
        };
        result = {
          'context': {'slot': contextSlot},
          'value': value,
        };
      }
      return http.Response(
        JsonRpcValueEncoder.encode({
          'jsonrpc': '2.0',
          'id': body['id'],
          'result': result,
        }),
        200,
      );
    }),
  );

  void setAccount(
    String address,
    String owner,
    List<int> bytes, {
    bool executable = false,
  }) {
    accounts[address] = {
      'owner': owner,
      'executable': executable,
      'lamports': 1000000,
      'data': [base64Encode(bytes), 'base64'],
    };
  }

  @override
  Stream<JsonRpcSubscriptionEvent<K, T>> subscribe<K extends Object, T>(
    Map<K, JsonRpcSubscription<T>> requests,
  ) {
    final keys = requests.keys.cast<String>().toSet();
    subscriptions = keys;
    final controller = StreamController<JsonRpcSubscriptionEvent<K, T>>(
      onCancel: () {
        if (identical(subscriptions, keys)) subscriptions = {};
      },
    );
    reconnect = () => controller.add(JsonRpcSubscriptionsReady<K, T>());
    notify = (address, slot) {
      final key = requests.keys.singleWhere((key) => key == address);
      final result = requests[key]!.decodeNotification({
        'context': {'slot': slot},
      });
      controller.add(JsonRpcNotification(key, result));
    };
    return controller.stream;
  }
}
