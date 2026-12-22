import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

import '../network/block_time.dart';
import '../network/slot.dart';
import 'blockhash.dart';
import 'compute_budget_program.dart';
import 'transaction_account.dart';
import 'transaction_account_index.dart';
import 'transaction_byte_size.dart';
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
    required Blockhash recentBlockhash,
    required TransactionByteSize serializedSize,
    required Slot slot,
    TransactionConfig? transactionConfig,
    required BlockTime? blockTime,
    required List<TransactionSignature> signatures,
    required List<TransactionAccount> accounts,
    required List<TransactionInstruction> instructions,
    required TransactionMeta? meta,
  }) = _Transaction;

  static final _defaultHeapSize = TransactionByteSize(32 * 1024);

  /// Requested heap frame per program, including the runtime default.
  TransactionByteSize? get heapSize {
    if (version == TransactionVersion.v1) {
      return transactionConfig?.heapSize ?? _defaultHeapSize;
    }
    TransactionByteSize? requested;
    for (final instruction in instructions) {
      final bytes = instruction.data.bytes;
      if (bytes.firstOrNull != ComputeBudgetProgram.requestHeapFrame ||
          accountAt(instruction.programIdIndex).pubkey !=
              ComputeBudgetProgram.programId) {
        continue;
      }
      // A failed transaction can contain a truncated or duplicate request.
      if (bytes.length < 5 || requested != null) return null;
      requested = TransactionByteSize(
        ByteData.sublistView(bytes).getUint32(1, Endian.little),
      );
    }
    return requested ?? _defaultHeapSize;
  }

  TransactionSignature get signature => signatures.first;

  TransactionAccount get feePayer => accounts.first;

  TransactionAccount accountAt(TransactionAccountIndex index) {
    return accounts[index.value];
  }
}
