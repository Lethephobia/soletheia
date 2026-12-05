import 'package:freezed_annotation/freezed_annotation.dart';

import '../program/program_account.dart';
import '../token/lamports.dart';
import '../token/mint_account.dart';
import '../token/token_account.dart';
import '../token/token_metadata_account.dart';
import '../token/token_multisig_account.dart';
import 'account_address.dart';
import 'account_data.dart';
import 'account_payload.dart';
import 'other_data_account.dart';
import 'system_account.dart';

part 'account.freezed.dart';

@freezed
sealed class Account with _$Account {
  const Account._();

  const factory Account.program(ProgramAccount value) = ProgramAccountVariant;

  const factory Account.system(SystemAccount value) = SystemAccountVariant;

  const factory Account.mint(MintAccount value) = MintAccountVariant;

  const factory Account.token(TokenAccount value) = TokenAccountVariant;

  const factory Account.tokenMultisig(TokenMultisigAccount value) =
      TokenMultisigAccountVariant;

  const factory Account.metadata(TokenMetadataAccount value) =
      TokenMetadataAccountVariant;

  const factory Account.otherData(OtherDataAccount value) =
      OtherDataAccountVariant;

  AccountAddress get address => value.accountAddress;
  AccountAddress get owner => value.ownerProgram;
  Lamports get lamports => value.lamports;
  bool get executable => value.executable;
  AccountData get data => value.data;
}
