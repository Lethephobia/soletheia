import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:solana_kit_rpc_spec_types/solana_kit_rpc_spec_types.dart';

class AccountRpcFixture extends JsonRpcWebSocketClient {
  AccountRpcFixture() : super(Uri.parse('ws://localhost'));

  final accounts = <String, Map<String, Object>>{};
  final requests = <({String method, List<dynamic> params})>[];
  Set<String> subscriptions = {};
  late void Function(String, int) notify;
  late void Function() reconnect;
  int status = 200;

  late final client = JsonRpcClient(
    Uri.parse('http://localhost'),
    client: MockClient((request) async {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final params = body['params'] as List<dynamic>;
      final method = body['method'] as String;
      requests.add((method: method, params: params));
      if (status != 200) return http.Response('', status);
      final value = switch (method) {
        'getAccountInfo' => accounts[params.first],
        'getMultipleAccounts' => [
          for (final address in params.first as List<dynamic>)
            accounts[address],
        ],
        _ => throw StateError(method),
      };
      return http.Response(
        stringifyJsonWithBigInts({
          'jsonrpc': '2.0',
          'id': body['id'],
          'result': {
            'context': {'slot': 100},
            'value': value,
          },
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
    subscriptions = requests.keys.cast<String>().toSet();
    final controller = StreamController<JsonRpcSubscriptionEvent<K, T>>(
      onCancel: () {
        subscriptions = {};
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
