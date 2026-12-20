import 'dart:async';

import 'package:collection/collection.dart';

import 'account_slot_subscription.dart';
import 'json_rpc_account_data.dart';
import 'json_rpc_client.dart';
import 'json_rpc_subscription_event.dart';
import 'json_rpc_watch.dart';
import 'json_rpc_web_socket_client.dart';

/// A single watch whose snapshot may refer to additional on-chain accounts.
class JsonRpcAccountWatch<T> {
  JsonRpcAccountWatch(this.socket, this.refreshInterval);

  final JsonRpcWebSocketClient socket;
  final Duration refreshInterval;
  static const commitment = 'confirmed';

  var minContextSlot = 0;
  var _addresses = <String>{};
  bool get hasSubscriptions => _addresses.isNotEmpty;
  var _stopped = false;
  bool get isStopped => _stopped;
  final _dirty = <String>{};
  StreamSubscription<JsonRpcSubscriptionEvent<String, int>>? _subscription;
  StreamSubscription<JsonRpcSubscriptionEvent<String, int>>? _previous;
  Timer? _handover;
  late final _events = StreamController<JsonRpcSubscriptionEvent<String, int>>(
    onCancel: () async {
      _stopped = true;
      _handover?.cancel();
      await _previous?.cancel();
      await _subscription?.cancel();
    },
  );

  Future<void> subscribe(Set<String> addresses) async {
    if (_stopped || const SetEquality<String>().equals(addresses, _addresses)) {
      return;
    }
    _handover?.cancel();
    await _previous?.cancel();
    if (_stopped) return;
    _previous = _subscription;
    _addresses = addresses;
    _subscription = socket
        .subscribe({
          for (final address in addresses)
            address: AccountSlotSubscription.account(
              address,
              commitment: commitment,
            ),
        })
        .listen((event) {
          if (_stopped) return;
          if (event case JsonRpcNotification(:final result)) {
            if (result > minContextSlot) minContextSlot = result;
          }
          if (!identical(addresses, _addresses)) {
            // An old key may no longer exist in the new dependency set.
            _events.add(const JsonRpcSubscriptionsReady());
            return;
          }
          if (event is JsonRpcSubscriptionsReady) _finishHandover();
          _events.add(event);
        }, onError: _events.addError);
    if (_previous != null) {
      // Keep the prior feed until acknowledgement, but bound the overlap
      // when the replacement socket is unavailable.
      _handover = Timer(socket.config.handoverTimeout, _finishHandover);
    }
  }

  void _finishHandover() {
    _handover?.cancel();
    unawaited(_previous?.cancel());
    _previous = null;
  }

  Future<Map<String, JsonRpcAccountData?>> read(
    JsonRpcClient client,
    Iterable<String> addresses, {
    int? dataLength,
  }) async {
    if (_stopped) return const {};
    final snapshot = await client.accounts.read(
      addresses,
      minContextSlot: minContextSlot,
      commitment: commitment,
      dataLength: dataLength,
      isCancelled: () => _stopped,
    );
    if (snapshot.slot > minContextSlot) minContextSlot = snapshot.slot;
    return snapshot.accounts;
  }

  /// A null change set requests a full snapshot, including after a failed read.
  Stream<T> snapshots(Future<T> Function(Set<String>? changed) read) {
    var needsRefresh = true;
    final snapshots = JsonRpcWatch<T>(refreshInterval: refreshInterval)
        .watch<String, int>(
          events: _events.stream,
          onNotification: (address, _) => _dirty.add(address),
          read: ({required bool refreshAll}) async {
            final changed = refreshAll || needsRefresh ? null : Set.of(_dirty);
            _dirty.clear();
            needsRefresh = true;
            final result = await read(changed);
            needsRefresh = false;
            return result;
          },
        );
    T? previous;
    var hasPrevious = false;
    return snapshots.transform(
      StreamTransformer.fromHandlers(
        handleData: (value, sink) {
          if (hasPrevious &&
              const DeepCollectionEquality().equals(previous, value)) {
            return;
          }
          previous = value;
          hasPrevious = true;
          sink.add(value);
        },
        handleError: (Object error, StackTrace stack, sink) {
          hasPrevious = false;
          sink.addError(error, stack);
        },
      ),
    );
  }
}
