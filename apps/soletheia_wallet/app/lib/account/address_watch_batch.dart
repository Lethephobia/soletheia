import 'dart:async';

import 'package:application/account.dart';

import '../retry/watch_with_retry.dart';

/// Groups address providers opened together without restarting earlier reads
/// when a later screen requests another group.
class AddressWatchBatch<T> {
  AddressWatchBatch(this._open);

  final Stream<Map<AccountAddress, T>> Function(Set<AccountAddress>) _open;
  final _pending = <StreamController<T?>, AccountAddress>{};

  Stream<T?> watch(AccountAddress address) {
    late final StreamController<T?> controller;
    controller = StreamController<T?>(
      onListen: () {
        if (_pending.isEmpty) scheduleMicrotask(_flush);
        _pending[controller] = address;
      },
      onCancel: () => _pending.remove(controller),
    );
    return controller.stream;
  }

  void _flush() {
    if (_pending.isEmpty) return;
    final listeners = Map.of(_pending);
    _pending.clear();
    StreamSubscription<Map<AccountAddress, T>>? subscription;
    var scheduled = false;
    void subscribe() {
      scheduled = false;
      if (listeners.isEmpty) return;
      final keys = Set<AccountAddress>.unmodifiable(listeners.values);
      subscription = watchWithRetry(() => _open(keys)).listen(
        (records) {
          for (final entry in listeners.entries) {
            entry.key.add(records[entry.value]);
          }
        },
        onError: (Object error, StackTrace stack) {
          for (final controller in listeners.keys) {
            controller.addError(error, stack);
          }
        },
        onDone: () {
          final remaining = listeners.keys.toList();
          listeners.clear();
          for (final controller in remaining) {
            unawaited(controller.close());
          }
        },
      );
    }

    for (final controller in listeners.keys) {
      controller.onCancel = () {
        final removed = listeners.remove(controller);
        if (removed == null || listeners.containsValue(removed)) return;
        unawaited(subscription?.cancel());
        if (!scheduled && listeners.isNotEmpty) {
          scheduled = true;
          scheduleMicrotask(subscribe);
        }
      };
    }
    subscribe();
  }
}
