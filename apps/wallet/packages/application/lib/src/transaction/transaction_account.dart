import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'transaction_account_source.dart';

part 'transaction_account.freezed.dart';

/// Message-level privileges. A CPI can use different privileges for a PDA.
@Freezed(copyWith: false)
sealed class TransactionAccount with _$TransactionAccount {
  const factory TransactionAccount({
    required AccountAddress pubkey,
    required bool signer,
    required bool writable,
    required TransactionAccountSource source,
  }) = _TransactionAccount;
}
