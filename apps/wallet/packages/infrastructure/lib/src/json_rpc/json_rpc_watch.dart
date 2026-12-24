import 'dart:async';

import 'json_rpc_subscription_event.dart';

class JsonRpcWatch<T> {
  const JsonRpcWatch({required this.refreshInterval});

  final Duration refreshInterval;

  Stream<T> watch<K, N>({
    required Stream<JsonRpcSubscriptionEvent<K, N>> events,
    required void Function(K key, N notification) onNotification,
    required Future<T> Function({required bool refreshAll}) read,
    void Function()? onCancel,
  }) {
    Timer? poll;
    Timer? refresh;
    late StreamSubscription<JsonRpcSubscriptionEvent<K, N>> subscription;
    late StreamController<T> controller;
    var stopped = false;
    var reading = false;
    var pending = false;
    var fullRefreshPending = false;

    void schedule({bool refreshAll = false}) {
      if (stopped) return;
      pending = true;
      fullRefreshPending |= refreshAll;
      if (reading || refresh != null) return;
      refresh = Timer(Duration.zero, () async {
        refresh = null;
        reading = true;
        pending = false;
        final fullRefresh = fullRefreshPending;
        fullRefreshPending = false;
        if (fullRefresh) poll?.cancel();
        try {
          final value = await read(refreshAll: fullRefresh);
          if (!stopped) controller.add(value);
        } on Object catch (error, stack) {
          if (!stopped) controller.addError(error, stack);
        } finally {
          if (fullRefresh && !stopped) {
            poll = Timer(refreshInterval, () => schedule(refreshAll: true));
          }
          reading = false;
          if (pending) schedule();
        }
      });
    }

    controller = StreamController<T>(
      onListen: () {
        schedule(refreshAll: true);
        subscription = events.listen(
          (event) {
            switch (event) {
              case JsonRpcSubscriptionsReady():
                schedule(refreshAll: true);
              case JsonRpcNotification(:final key, :final result):
                onNotification(key, result);
                schedule();
            }
          },
          onError: (Object error, StackTrace stack) {
            // Periodic reads continue while the WebSocket reconnects.
          },
        );
      },
      onCancel: () async {
        stopped = true;
        onCancel?.call();
        poll?.cancel();
        refresh?.cancel();
        await subscription.cancel();
      },
    );
    return controller.stream;
  }
}
