import 'dart:async';

import 'package:infrastructure/json_rpc.dart';
import 'package:test/test.dart';

void main() {
  test(
    'coalesces notifications received during a read into one follow-up',
    () async {
      final events = StreamController<JsonRpcSubscriptionEvent<String, int>>(
        sync: true,
      );
      final started = Completer<void>();
      final firstRead = Completer<int>();
      final refreshes = <bool>[];
      var latestSlot = 0;
      final stream = const JsonRpcWatch<int>(refreshInterval: Duration(days: 1))
          .watch(
            events: events.stream,
            onNotification: (_, slot) => latestSlot = slot,
            read: ({required refreshAll}) async {
              refreshes.add(refreshAll);
              if (!started.isCompleted) {
                started.complete();
                return firstRead.future;
              }
              return latestSlot;
            },
          );
      final values = StreamIterator(stream);
      addTearDown(events.close);
      addTearDown(values.cancel);
      final firstValue = values.moveNext();
      await started.future;
      events.add(const JsonRpcNotification('balance', 10));
      events.add(const JsonRpcNotification('balance', 11));
      await Future<void>.delayed(Duration.zero);
      expect(refreshes, [true]);
      firstRead.complete(0);
      expect(await firstValue, isTrue);
      expect(await values.moveNext(), isTrue);
      expect(values.current, 11);
      expect(refreshes, [true, false]);
    },
  );
}
