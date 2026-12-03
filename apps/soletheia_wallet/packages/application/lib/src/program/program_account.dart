import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../account/account_data.dart';
import '../account/account_payload.dart';
import '../token/lamports.dart';
import 'program_data.dart';

part 'program_account.freezed.dart';

@freezed
sealed class ProgramAccount extends AccountPayload with _$ProgramAccount {
  const ProgramAccount._();

  const factory ProgramAccount({
    required Lamports lamports,
    required AccountData data,
    required AccountAddress address,
    required AccountAddress owner,
    ProgramData? programData,
  }) = _ProgramAccount;

  @override
  AccountAddress get accountAddress => address;

  @override
  AccountAddress get ownerProgram => owner;

  @override
  bool get executable => true;
}
