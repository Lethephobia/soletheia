import 'package:freezed_annotation/freezed_annotation.dart';

import 'program_idl_type.dart';

part 'program_idl_enum_variant.freezed.dart';

/// A unit variant has no payload. Other variants carry a struct or a tuple.
@Freezed(copyWith: false)
sealed class ProgramIdlEnumVariant with _$ProgramIdlEnumVariant {
  const factory ProgramIdlEnumVariant({
    required String name,
    @Default([]) List<String> docs,
    int? discriminator,
    ProgramIdlType? type,
  }) = _ProgramIdlEnumVariant;
}
