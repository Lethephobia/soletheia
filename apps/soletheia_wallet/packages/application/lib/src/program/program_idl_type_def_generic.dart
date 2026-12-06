import 'package:freezed_annotation/freezed_annotation.dart';

part 'program_idl_type_def_generic.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramIdlTypeDefGeneric with _$ProgramIdlTypeDefGeneric {
  const factory ProgramIdlTypeDefGeneric.type(String name) = TypeIdlGeneric;

  const factory ProgramIdlTypeDefGeneric.constant({
    required String name,
    required String type,
  }) = ConstIdlGeneric;
}
