import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'program_idl_pda.dart';
import 'program_idl_signer.dart';
import 'program_idl_value.dart';

part 'program_idl_instruction_account.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramIdlInstructionAccount with _$ProgramIdlInstructionAccount {
  const factory ProgramIdlInstructionAccount.single({
    required String name,
    @Default([]) List<String> docs,
    @Default(false) bool writable,
    @Default(false) bool signer,
    @Default(false) bool optional,
    AccountAddress? address,
    ProgramIdlPda? pda,
    @Default([]) List<String> relations,
  }) = AnchorIdlInstructionAccount;

  const factory ProgramIdlInstructionAccount.composite({
    required String name,
    required List<ProgramIdlInstructionAccount> accounts,
  }) = AnchorIdlInstructionAccounts;

  const factory ProgramIdlInstructionAccount.codama({
    required String name,
    @Default([]) List<String> docs,
    required bool isWritable,
    required ProgramIdlSigner isSigner,
    @Default(false) bool isOptional,
    String? accountLink,
    ProgramIdlValue? defaultValue,
  }) = CodamaIdlInstructionAccount;
}
