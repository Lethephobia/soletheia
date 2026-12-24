import 'package:freezed_annotation/freezed_annotation.dart';

import 'decimal_string.dart';
import 'interest_rate_basis_points_exception.dart';

part 'interest_rate_basis_points.freezed.dart';

/// An annual interest rate in signed basis points.
@Freezed(copyWith: false)
sealed class InterestRateBasisPoints with _$InterestRateBasisPoints {
  factory InterestRateBasisPoints(int value) = _InterestRateBasisPoints;

  InterestRateBasisPoints._(this.value) {
    if (value < -32768 || value > 32767) {
      throw InterestRateBasisPointsOutOfRange(value);
    }
  }

  final int value;

  /// Returns the signed annual percentage without the percent sign.
  String toPercentageString() => decimalString(BigInt.from(value), 2);
}
