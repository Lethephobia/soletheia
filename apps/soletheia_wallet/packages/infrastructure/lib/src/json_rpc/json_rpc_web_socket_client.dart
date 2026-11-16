import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:uuid/uuid.dart';

import 'json_rpc_exception.dart';
import 'json_rpc_method.dart';
import 'json_rpc_response.dart';
import 'json_rpc_subscription.dart';
import 'json_rpc_subscription_event.dart';
import 'json_rpc_web_socket_client_config.dart';

class JsonRpcWebSocketClient {
  const JsonRpcWebSocketClient(
    this.endpoint, {
    this.config = const JsonRpcWebSocketClientConfig(),
  });

  final Uri endpoint;
  final JsonRpcWebSocketClientConfig config;

  /// Multiplexes the requests on one connection until the listener cancels.
  Stream<JsonRpcSubscriptionEvent<K, T>> subscribe<K extends Object, T>(
    Map<K, JsonRpcSubscription<T>> requests,
  ) {
    if (requests.isEmpty) throw ArgumentError.value(requests, 'requests');
    final entries = requests.entries.toList(growable: false);
    late StreamController<JsonRpcSubscriptionEvent<K, T>> events;
    HttpClient? transport;
    WebSocket? activeSocket;
    Timer? retry;
    bool cancelled = false;

    Future<void> connect() async {
      final client = HttpClient()..connectionTimeout = config.timeout;
      transport = client;
      Timer? handshake;
      WebSocket? socket;
      try {
        socket = await WebSocket.connect(
          endpoint.toString(),
          customClient: client,
        ).timeout(config.timeout);
        if (cancelled) return;
        activeSocket = socket;
        socket.pingInterval = config.pingInterval;
        final pending = <String, MapEntry<K, JsonRpcSubscription<T>>>{};
        final subscriptions = <int, MapEntry<K, JsonRpcSubscription<T>>>{};
        for (final entry in entries) {
          final id = const Uuid().v4();
          pending[id] = entry;
          socket.add(jsonEncode(entry.value.toJson(id)));
        }
        handshake = Timer(config.timeout, () => socket?.close());
        await for (final message in socket) {
          if (cancelled || message is! String) break;
          final json = jsonDecode(message);
          if (json case {'id': final String id}) {
            final entry = pending.remove(id);
            if (entry == null) throw const JsonRpcInvalidResponse();
            final rawResult = JsonRpcResponse.readResult(json, requestId: id);
            final subscriptionId = entry.value.decodeResult(rawResult);
            if (subscriptions.containsKey(subscriptionId)) {
              throw const JsonRpcInvalidResponse();
            }
            subscriptions[subscriptionId] = entry;
            if (pending.isEmpty) {
              handshake.cancel();
              events.add(JsonRpcSubscriptionsReady<K, T>());
            }
          } else if (json case {
            'jsonrpc': JsonRpcMethod.version,
            'method': String(),
            'params': {'subscription': final int id, 'result': final result},
          }) {
            final entry = subscriptions[id];
            if (entry != null) {
              events.add(
                JsonRpcNotification(
                  entry.key,
                  entry.value.decodeNotification(result),
                ),
              );
            }
          } else {
            throw const JsonRpcInvalidResponse();
          }
        }
      } on Exception catch (error, stack) {
        if (!cancelled) events.addError(error, stack);
      } finally {
        handshake?.cancel();
        client.close(force: true);
        await socket?.close();
        activeSocket = null;
        if (!cancelled) retry = Timer(config.reconnectInterval, connect);
      }
    }

    events = StreamController(
      onListen: connect,
      onCancel: () async {
        cancelled = true;
        retry?.cancel();
        transport?.close(force: true);
        await activeSocket?.close();
      },
    );
    return events.stream;
  }
}
