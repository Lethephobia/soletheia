import 'package:freezed_annotation/freezed_annotation.dart';

import 'recheck_delay_exception.dart';

part 'recheck_delay.freezed.dart';

/// A positive delay between transaction status checks.
@Freezed(copyWith: false)
sealed class RecheckDelay with _$RecheckDelay {
  factory RecheckDelay(Duration value) = _RecheckDelay;

  RecheckDelay._(this.value) {
    if (value <= Duration.zero) {
      throw InvalidRecheckDelay(value);
    }
  }

  final Duration value;

  /// Doubles the delay without exceeding [max].
  RecheckDelay next({required RecheckDelay max}) {
    // Check before doubling to avoid overflowing the microsecond count.
    if (value >= max.value - value) {
      return max;
    }
    return RecheckDelay(value * 2);
  }
}
