import 'package:freezed_annotation/freezed_annotation.dart';

import '../network/block_time.dart';
import '../network/slot.dart';
import 'transaction_account.dart';
import 'transaction_account_index.dart';
import 'transaction_config.dart';
import 'transaction_instruction.dart';
import 'transaction_meta.dart';
import 'transaction_signature.dart';
import 'transaction_version.dart';

part 'transaction.freezed.dart';

/// A transaction and its execution record, with account keys in runtime order.
@Freezed(copyWith: false)
sealed class Transaction with _$Transaction {
  const Transaction._();

  const factory Transaction({
    required TransactionVersion version,
    required Slot slot,
    TransactionConfig? transactionConfig,
    required BlockTime? blockTime,
    required List<TransactionSignature> signatures,
    required List<TransactionAccount> accounts,
    required List<TransactionInstruction> instructions,
    required TransactionMeta? meta,
  }) = _Transaction;

  TransactionSignature get signature => signatures.first;

  TransactionAccount get feePayer => accounts.first;

  TransactionAccount accountAt(TransactionAccountIndex index) {
    return accounts[index.value];
  }
}
