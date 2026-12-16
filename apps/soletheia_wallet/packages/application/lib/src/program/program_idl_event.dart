import 'package:freezed_annotation/freezed_annotation.dart';

import 'program_idl_discriminator.dart';
import 'program_idl_discriminator_rule.dart';
import 'program_idl_entry_id.dart';
import 'program_idl_field.dart';
import 'program_idl_type.dart';

part 'program_idl_event.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramIdlEvent with _$ProgramIdlEvent {
  const ProgramIdlEvent._();

  ProgramIdlEntryId get id => ProgramIdlEntryId.fromEvent(this);

  const factory ProgramIdlEvent.anchor({
    required String name,
    @Default([]) List<String> docs,
    ProgramIdlDiscriminator? discriminator,
    @Default([]) List<ProgramIdlField> fields,
  }) = AnchorIdlEvent;

  const factory ProgramIdlEvent.codama({
    required String name,
    @Default([]) List<String> docs,
    required ProgramIdlType data,
    @Default([]) List<ProgramIdlDiscriminatorRule> discriminators,
  }) = CodamaIdlEvent;
}
