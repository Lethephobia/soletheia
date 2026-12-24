import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:soletheia/retry/retry_backoff.dart';
import 'package:soletheia/retry/watch_with_retry.dart';

void main() {
  test('caps retry delays at thirty seconds', () {
    expect(
      List.generate(8, (attempt) => RetryBackoff.delay(attempt).inSeconds),
      [1, 2, 4, 8, 16, 30, 30, 30],
    );
  });

  testWidgets('backs off after failed subscriptions and stops on disposal', (
    tester,
  ) async {
    var opens = 0;
    final errors = <Object>[];
    final subscription = watchWithRetry<int>(() {
      opens++;
      if (opens == 1) throw Exception('offline');
      return Stream.error(Exception('offline'));
    }).listen(null, onError: errors.add);
    await tester.pump();
    expect(errors, hasLength(1));
    await tester.pump(const Duration(seconds: 1));
    expect(opens, 2);
    expect(errors, hasLength(2));
    await tester.pump(const Duration(milliseconds: 1999));
    expect(opens, 2);
    await tester.pump(const Duration(milliseconds: 1));
    expect(opens, 3);
    unawaited(subscription.cancel());
    await tester.pump(const Duration(minutes: 1));
    expect(opens, 3);
  });

  testWidgets('a live recovery cancels the timer and resets backoff', (
    tester,
  ) async {
    final streams = <StreamController<int>>[];
    final values = <int>[];
    final errors = <Object>[];
    final subscription = watchWithRetry(() {
      final stream = StreamController<int>();
      streams.add(stream);
      return stream.stream;
    }).listen(values.add, onError: errors.add);
    streams.single
      ..add(7)
      ..addError(Exception('offline'))
      ..addError(Exception('still offline'));
    await tester.pump();
    expect(errors, hasLength(1));
    await tester.pump(const Duration(seconds: 1));
    expect(streams, hasLength(2));
    expect(streams.first.hasListener, isFalse);
    streams.last
      ..addError(Exception('offline'))
      ..add(7);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(values, [7, 7]);
    expect(streams, hasLength(2));
    streams.last.addError(Exception('offline'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(streams, hasLength(3));
    unawaited(subscription.cancel());
    expect(streams.last.hasListener, isFalse);
  });
}
