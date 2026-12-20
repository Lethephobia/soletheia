import 'dart:async';

import 'package:fake_async/fake_async.dart';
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

  test('a full refresh honors queued slots and restarts the poll interval on completion', () {
    fakeAsync((time) {
      final events = StreamController<JsonRpcSubscriptionEvent<String, int>>();
      final first = Completer<int>();
      final reads = <(bool, int)>[];
      var slot = 0;
      final stream =
          const JsonRpcWatch<int>(refreshInterval: Duration(seconds: 1)).watch(
            events: events.stream,
            onNotification: (_, next) {
              if (next > slot) slot = next;
            },
            read: ({required refreshAll}) async {
              reads.add((refreshAll, slot));
              if (reads.length == 1) return first.future;
              return slot;
            },
          );
      final subscription = stream.listen((_) {});
      time.elapse(const Duration(seconds: 3));
      first.complete(0);
      time.flushMicrotasks();
      time.elapse(const Duration(milliseconds: 999));
      expect(reads, [(true, 0)]);
      Timer(const Duration(milliseconds: 1), () {
        events.add(const JsonRpcNotification('a', 150));
        events.add(const JsonRpcNotification('b', 130));
      });
      time.elapse(const Duration(milliseconds: 1));
      expect(reads, [(true, 0), (true, 150)]);
      unawaited(subscription.cancel());
      unawaited(events.close());
    });
  });
}
