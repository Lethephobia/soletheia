import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'signable_transaction.dart';

part 'built_transaction.freezed.dart';

/// A serialized v1 transaction and its account keys in message order.
@Freezed(copyWith: false)
final class BuiltTransaction with _$BuiltTransaction {
  BuiltTransaction({
    required this.transaction,
    required List<AccountAddress> accountKeys,
  }) : accountKeys = List.unmodifiable(accountKeys);

  final SignableTransaction transaction;
  final List<AccountAddress> accountKeys;
}
