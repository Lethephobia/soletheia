import 'package:freezed_annotation/freezed_annotation.dart';

import '../program/program_account.dart';
import '../token/lamports.dart';
import 'account_address.dart';
import 'account_data.dart';
import 'account_payload.dart';
import 'data_account.dart';
import 'system_account.dart';

part 'account.freezed.dart';

@freezed
sealed class Account with _$Account {
  const Account._();

  const factory Account.system(SystemAccount value) = SystemAccountVariant;

  const factory Account.program(ProgramAccount value) = ProgramAccountVariant;

  const factory Account.data(DataAccount value) = DataAccountVariant;

  AccountAddress get address => value.accountAddress;
  AccountAddress get owner => value.ownerProgram;
  Lamports get lamports => value.lamports;
  bool get executable => value.executable;
  AccountData get data => value.data;
}
