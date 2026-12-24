import 'package:freezed_annotation/freezed_annotation.dart';

import '../token/lamports.dart';
import 'account_address.dart';
import 'account_data.dart';
import 'account_payload.dart';

part 'other_data_account.freezed.dart';

@freezed
sealed class OtherDataAccount extends AccountPayload with _$OtherDataAccount {
  const OtherDataAccount._();

  const factory OtherDataAccount({
    required AccountAddress address,
    required AccountAddress owner,
    required Lamports lamports,
    required AccountData data,
  }) = _OtherDataAccount;

  @override
  AccountAddress get accountAddress => address;

  @override
  AccountAddress get ownerProgram => owner;
}
