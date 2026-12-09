import 'package:freezed_annotation/freezed_annotation.dart';

import 'cost_units_exception.dart';

part 'cost_units.freezed.dart';

@Freezed(copyWith: false)
sealed class CostUnits with _$CostUnits {
  factory CostUnits(BigInt value) = _CostUnits;

  CostUnits._(this.value) {
    if (value.isNegative || value.bitLength > 64) {
      throw CostUnitsOutOfRange(value);
    }
  }

  final BigInt value;
}
