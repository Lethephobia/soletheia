import 'dart:async';

import 'package:collection/collection.dart';

import 'account_slot_subscription.dart';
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
  late final _events = StreamController<JsonRpcSubscriptionEvent<String, int>>(
    onCancel: () async {
      _stopped = true;
      await _subscription?.cancel();
    },
  );

  Future<void> subscribe(Set<String> addresses) async {
    if (_stopped || const SetEquality<String>().equals(addresses, _addresses)) {
      return;
    }
    await _subscription?.cancel();
    if (_stopped) return;
    _addresses = addresses;
    _subscription = socket
        .subscribe({
          for (final address in addresses)
            address: AccountSlotSubscription.account(
              address,
              commitment: commitment,
            ),
        })
        .listen(_events.add, onError: _events.addError);
  }

  /// A null change set requests a full snapshot, including after a failed read.
  Stream<T> snapshots(Future<T> Function(Set<String>? changed) read) {
    var needsRefresh = true;
    final snapshots = JsonRpcWatch<T>(refreshInterval: refreshInterval)
        .watch<String, int>(
          events: _events.stream,
          onNotification: (address, slot) {
            _dirty.add(address);
            if (slot > minContextSlot) minContextSlot = slot;
          },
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
