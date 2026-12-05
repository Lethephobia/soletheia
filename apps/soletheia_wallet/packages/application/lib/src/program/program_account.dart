import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../account/account_data.dart';
import '../account/account_payload.dart';
import '../token/lamports.dart';
import 'program_data.dart';
import 'program_name.dart';

part 'program_account.freezed.dart';

@freezed
sealed class ProgramAccount extends AccountPayload with _$ProgramAccount {
  const ProgramAccount._();

  static final nativeLoaderId = AccountAddress.fromBase58(
    'NativeLoader1111111111111111111111111111111',
  );

  const factory ProgramAccount.builtin({
    required AccountAddress address,
    required Lamports lamports,
    required AccountData data,
    ProgramName? name,
  }) = BuiltinProgramAccount;

  const factory ProgramAccount.deployed({
    required Lamports lamports,
    required AccountData data,
    required AccountAddress address,
    required AccountAddress owner,
    ProgramData? programData,
  }) = DeployedProgramAccount;

  @override
  AccountAddress get accountAddress => address;

  @override
  AccountAddress get ownerProgram {
    return switch (this) {
      BuiltinProgramAccount() => nativeLoaderId,
      DeployedProgramAccount(:final owner) => owner,
    };
  }

  @override
  bool get executable => true;
}
