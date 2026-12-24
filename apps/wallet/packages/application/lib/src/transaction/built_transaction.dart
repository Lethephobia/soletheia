import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'signable_transaction.dart';
import 'transaction_account.dart';

part 'built_transaction.freezed.dart';

/// A serialized v1 transaction and its account keys in message order.
@Freezed(copyWith: false)
final class BuiltTransaction with _$BuiltTransaction {
  BuiltTransaction({
    required this.transaction,
    required List<TransactionAccount> accounts,
  }) : accounts = List.unmodifiable(accounts);

  final SignableTransaction transaction;
  final List<TransactionAccount> accounts;

  List<AccountAddress> get accountKeys {
    return [for (final account in accounts) account.pubkey];
  }
}
