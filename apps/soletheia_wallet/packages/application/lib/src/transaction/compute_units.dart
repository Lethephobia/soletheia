import 'package:freezed_annotation/freezed_annotation.dart';

import 'compute_units_exception.dart';

part 'compute_units.freezed.dart';

@Freezed(copyWith: false)
sealed class ComputeUnits with _$ComputeUnits {
  factory ComputeUnits(BigInt value) = _ComputeUnits;

  ComputeUnits._(this.value) {
    if (value.isNegative || value.bitLength > 64) {
      throw ComputeUnitsOutOfRange(value);
    }
  }

  final BigInt value;
}
