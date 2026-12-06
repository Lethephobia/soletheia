import 'package:freezed_annotation/freezed_annotation.dart';

import 'program_idl_signer.dart';
import 'program_idl_value.dart';

part 'program_idl_remaining_accounts.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramIdlRemainingAccounts with _$ProgramIdlRemainingAccounts {
  const factory ProgramIdlRemainingAccounts({
    required ProgramIdlValue value,
    @Default([]) List<String> docs,
    @Default(false) bool isOptional,
    @Default(false) bool isWritable,
    @Default(ProgramIdlSigner.notRequired) ProgramIdlSigner isSigner,
  }) = _ProgramIdlRemainingAccounts;
}
