import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../account/account_data.dart';
import '../account/account_payload.dart';
import 'lamports.dart';
import 'token_program.dart';

part 'token_multisig_account.freezed.dart';

/// An initialized SPL Token multisig with its registered signers in wire order.
@freezed
sealed class TokenMultisigAccount extends AccountPayload
    with _$TokenMultisigAccount {
  const TokenMultisigAccount._();

  const factory TokenMultisigAccount({
    required AccountAddress address,
    required TokenProgram program,
    required Lamports lamports,
    required AccountData data,
    required int numRequiredSigners,
    required List<AccountAddress> signers,
  }) = _TokenMultisigAccount;

  @override
  AccountAddress get accountAddress => address;

  @override
  AccountAddress get ownerProgram => program.address;
}
