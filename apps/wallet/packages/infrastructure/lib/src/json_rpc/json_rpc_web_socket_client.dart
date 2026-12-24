import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:application/json.dart';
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
    required this.deserializer,
    this.config = const JsonRpcWebSocketClientConfig(),
  });

  final Uri endpoint;
  final JsonDeserializer deserializer;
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
    var retryDelay = config.reconnectInterval;

    Future<void> connect() async {
      final client = HttpClient()..connectionTimeout = config.timeout;
      transport = client;
      Timer? handshake;
      var ready = false;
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
        final early = <JsonRpcNotification<K, T>>[];
        for (final entry in entries) {
          final id = const Uuid().v4();
          pending[id] = entry;
          socket.add(jsonEncode(entry.value.toJson(id)));
        }
        handshake = Timer(config.timeout, () => socket?.close());
        await for (final message in socket) {
          if (cancelled) break;
          final bytes = switch (message) {
            final String text => utf8.encode(text),
            final Uint8List data => data,
            final List<int> data => Uint8List.fromList(data),
            _ => throw const JsonRpcInvalidResponse(),
          };
          final json = await deserializer.deserialize(bytes);
          if (cancelled) break;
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
              ready = true;
              retryDelay = config.reconnectInterval;
              events.add(JsonRpcSubscriptionsReady<K, T>());
              for (final notification in early) {
                events.add(notification);
              }
              early.clear();
            }
          } else if (json case {
            'jsonrpc': JsonRpcMethod.version,
            'method': String(),
            'params': {'subscription': final int id, 'result': final result},
          }) {
            final entry = subscriptions[id];
            if (entry == null) throw const JsonRpcInvalidResponse();
            final notification = JsonRpcNotification(
              entry.key,
              entry.value.decodeNotification(result),
            );
            if (ready) {
              events.add(notification);
            } else {
              // One subscription may notify before the other requests are acknowledged.
              if (early.length >= 1024) throw const JsonRpcInvalidResponse();
              early.add(notification);
            }
          } else {
            throw const JsonRpcInvalidResponse();
          }
        }
      } on JsonDeserializerException catch (_, stack) {
        if (!cancelled) events.addError(const JsonRpcInvalidResponse(), stack);
      } on Exception catch (error, stack) {
        if (!cancelled) events.addError(error, stack);
      } finally {
        handshake?.cancel();
        client.close(force: true);
        await socket?.close();
        activeSocket = null;
        if (!cancelled) {
          retry = Timer(retryDelay, connect);
          if (!ready && retryDelay < config.maxReconnectInterval) {
            final next = retryDelay * 2;
            retryDelay = next < config.maxReconnectInterval
                ? next
                : config.maxReconnectInterval;
          }
        }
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
