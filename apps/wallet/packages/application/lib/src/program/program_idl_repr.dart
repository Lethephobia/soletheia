import 'package:freezed_annotation/freezed_annotation.dart';

part 'program_idl_repr.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramIdlRepr with _$ProgramIdlRepr {
  const factory ProgramIdlRepr({
    required String kind,
    @Default(false) bool packed,
    int? align,
  }) = _ProgramIdlRepr;
}
