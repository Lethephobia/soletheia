import 'package:freezed_annotation/freezed_annotation.dart';

import 'program_idl_value.dart';

part 'program_idl_discriminator_rule.freezed.dart';

/// All of the Codama rules on a definition must match.
@Freezed(copyWith: false)
sealed class ProgramIdlDiscriminatorRule with _$ProgramIdlDiscriminatorRule {
  const factory ProgramIdlDiscriminatorRule.field({
    required String name,
    required int offset,
  }) = FieldIdlDiscriminator;

  const factory ProgramIdlDiscriminatorRule.size(int size) =
      SizeIdlDiscriminator;

  const factory ProgramIdlDiscriminatorRule.constant({
    required int offset,
    required ProgramIdlValue constant,
  }) = ConstantIdlDiscriminator;

  const factory ProgramIdlDiscriminatorRule.unknown(String kind) =
      UnknownIdlDiscriminator;
}
