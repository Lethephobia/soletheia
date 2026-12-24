import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

abstract final class RetryBackoff {
  static const _seconds = [1, 2, 4, 8, 16, 30];

  static Duration delay(int attempt) {
    return Duration(seconds: _seconds[attempt.clamp(0, _seconds.length - 1)]);
  }

  /// Cancels the wait when the owning operation is disposed or rebuilt.
  static Future<bool> wait(Ref ref, int attempt) async {
    if (!ref.mounted) return false;
    final ready = Completer<void>();
    final timer = Timer(delay(attempt), ready.complete);
    final unregister = ref.onDispose(() {
      timer.cancel();
      if (!ready.isCompleted) ready.complete();
    });
    await ready.future;
    unregister();
    return ref.mounted;
  }
}
