import 'package:freezed_annotation/freezed_annotation.dart';

import 'program_idl_type.dart';

part 'program_idl_generic_arg.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramIdlGenericArg with _$ProgramIdlGenericArg {
  const factory ProgramIdlGenericArg.type(ProgramIdlType type) =
      TypeIdlGenericArg;

  const factory ProgramIdlGenericArg.constant(String value) =
      ConstIdlGenericArg;
}
