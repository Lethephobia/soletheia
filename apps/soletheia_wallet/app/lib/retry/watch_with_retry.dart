import 'dart:async';

import 'retry_read.dart';

/// Lets a live subscription recover before replacing it. A successful event
/// cancels the pending retry, including when the value itself hasn't changed.
Stream<T> watchWithRetry<T>(Stream<T> Function() open) {
  late final StreamController<T> controller;
  StreamSubscription<T>? subscription;
  Timer? retry;
  var attempt = 0;
  var stopped = false;

  void listen() {
    void onError(Object error, StackTrace stack) {
      if (stopped || retry != null) return;
      controller.addError(error, stack);
      final delay = retryRead(attempt++, error);
      if (delay == null) return;
      retry = Timer(delay, () {
        // Cancel detaches the listener immediately. The previous connection
        // may still be closing when the new read starts.
        unawaited(subscription?.cancel());
        subscription = null;
        retry = null;
        if (!stopped && !controller.isPaused) listen();
      });
    }

    try {
      subscription = open().listen(
        (value) {
          retry?.cancel();
          retry = null;
          attempt = 0;
          controller.add(value);
        },
        onError: onError,
        onDone: () {
          if (retry == null) controller.close();
        },
      );
    } on Exception catch (error, stack) {
      onError(error, stack);
    }
  }

  controller = StreamController<T>(
    onListen: listen,
    onPause: () => subscription?.pause(),
    onResume: () {
      if (subscription == null && retry == null) {
        listen();
      } else {
        subscription?.resume();
      }
    },
    onCancel: () async {
      stopped = true;
      retry?.cancel();
      await subscription?.cancel();
    },
  );
  return controller.stream;
}
