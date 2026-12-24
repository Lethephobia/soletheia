import 'package:freezed_annotation/freezed_annotation.dart';

import 'decimal_string.dart';
import 'transfer_fee_basis_points_exception.dart';

part 'transfer_fee_basis_points.freezed.dart';

/// A Token-2022 transfer fee rate, in hundredths of a percent.
@Freezed(copyWith: false)
sealed class TransferFeeBasisPoints with _$TransferFeeBasisPoints {
  factory TransferFeeBasisPoints(int value) = _TransferFeeBasisPoints;

  TransferFeeBasisPoints._(this.value) {
    if (value < 0 || value > 10000) {
      throw TransferFeeBasisPointsOutOfRange(value);
    }
  }

  final int value;

  /// Returns the decimal percentage without the percent sign.
  String toPercentageString() => decimalString(BigInt.from(value), 2);
}
