import 'package:freezed_annotation/freezed_annotation.dart';

part 'program_idl_discriminator.freezed.dart';

/// Anchor discriminator bytes in wire order. The length is program-defined.
@Freezed(copyWith: false)
sealed class ProgramIdlDiscriminator with _$ProgramIdlDiscriminator {
  const factory ProgramIdlDiscriminator(List<int> bytes) =
      _ProgramIdlDiscriminator;
}
