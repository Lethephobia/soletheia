import 'package:freezed_annotation/freezed_annotation.dart';

import '../token/lamports.dart';
import 'account_address.dart';
import 'account_data.dart';
import 'account_payload.dart';

part 'system_account.freezed.dart';

@freezed
sealed class SystemAccount extends AccountPayload with _$SystemAccount {
  const SystemAccount._();

  static final programId = AccountAddress.fromBase58(
    '11111111111111111111111111111111',
  );

  const factory SystemAccount({
    required AccountAddress address,
    required Lamports lamports,
    required AccountData data,
  }) = _SystemAccount;

  @override
  AccountAddress get accountAddress => address;

  @override
  AccountAddress get ownerProgram => programId;
}
