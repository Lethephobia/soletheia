import 'package:freezed_annotation/freezed_annotation.dart';

import 'program_idl_type.dart';
import 'program_idl_value.dart';

part 'program_idl_seed.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramIdlSeed with _$ProgramIdlSeed {
  const factory ProgramIdlSeed.constant(List<int> value) = ConstantIdlSeed;

  const factory ProgramIdlSeed.variable(String name) = VariableIdlSeed;

  const factory ProgramIdlSeed.value(ProgramIdlValue value) = ValueIdlSeed;

  const factory ProgramIdlSeed.arg(String path) = ArgumentIdlSeed;

  const factory ProgramIdlSeed.account({
    required String path,
    String? account,
  }) = AccountIdlSeed;

  const factory ProgramIdlSeed.legacyConstant({
    required ProgramIdlType type,
    required ProgramIdlValue value,
  }) = LegacyConstantIdlSeed;
}
