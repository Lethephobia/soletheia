import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'program_data.dart';

part 'program_account.freezed.dart';

@freezed
sealed class ProgramAccount with _$ProgramAccount {
  const factory ProgramAccount({
    required AccountAddress address,
    required AccountAddress owner,
    required bool executable,
    ProgramData? programData,
  }) = _ProgramAccount;
}
