import 'package:freezed_annotation/freezed_annotation.dart';

import 'scaled_ui_amount_multiplier_exception.dart';

part 'scaled_ui_amount_multiplier.freezed.dart';

/// A positive, normal binary64 multiplier for a mint's displayed amount.
@Freezed(copyWith: false)
sealed class ScaledUiAmountMultiplier with _$ScaledUiAmountMultiplier {
  factory ScaledUiAmountMultiplier(double value) = _ScaledUiAmountMultiplier;

  ScaledUiAmountMultiplier._(this.value) {
    if (!value.isFinite || value < _minNormal) {
      throw ScaledUiAmountMultiplierOutOfRange(value);
    }
  }

  static const _minNormal = 2.2250738585072014e-308;

  final double value;
}
