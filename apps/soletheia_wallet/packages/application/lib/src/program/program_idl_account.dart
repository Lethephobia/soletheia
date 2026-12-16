import 'package:freezed_annotation/freezed_annotation.dart';

import 'program_idl_discriminator.dart';
import 'program_idl_discriminator_rule.dart';
import 'program_idl_entry_id.dart';
import 'program_idl_type.dart';

part 'program_idl_account.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramIdlAccount with _$ProgramIdlAccount {
  const ProgramIdlAccount._();

  ProgramIdlEntryId get id => ProgramIdlEntryId.fromAccount(this);

  const factory ProgramIdlAccount.anchor({
    required String name,
    @Default([]) List<String> docs,
    ProgramIdlDiscriminator? discriminator,
    ProgramIdlType? type,
  }) = AnchorIdlAccountDefinition;

  const factory ProgramIdlAccount.codama({
    required String name,
    @Default([]) List<String> docs,
    required ProgramIdlType data,
    int? size,
    String? pda,
    @Default([]) List<ProgramIdlDiscriminatorRule> discriminators,
  }) = CodamaIdlAccount;
}
