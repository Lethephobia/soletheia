import 'package:freezed_annotation/freezed_annotation.dart';

import 'compute_units.dart';

part 'compute_unit_limit.freezed.dart';

@Freezed(copyWith: false)
sealed class ComputeUnitLimit with _$ComputeUnitLimit {
  const factory ComputeUnitLimit.auto() = AutoComputeUnitLimit;

  const factory ComputeUnitLimit.fixed(ComputeUnits value) =
      FixedComputeUnitLimit;
}
