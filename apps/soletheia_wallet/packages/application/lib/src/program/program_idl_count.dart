import 'package:freezed_annotation/freezed_annotation.dart';

import 'program_idl_type.dart';

part 'program_idl_count.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramIdlCount with _$ProgramIdlCount {
  const factory ProgramIdlCount.fixed(int value) = FixedIdlCount;

  const factory ProgramIdlCount.generic(String name) = GenericIdlCount;

  const factory ProgramIdlCount.prefixed(ProgramIdlType prefix) =
      PrefixedIdlCount;

  const factory ProgramIdlCount.remainder() = RemainderIdlCount;
}
