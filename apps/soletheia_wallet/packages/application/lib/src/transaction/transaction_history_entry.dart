import 'package:freezed_annotation/freezed_annotation.dart';

import '../network/block_time.dart';
import '../network/slot.dart';
import 'transaction_confirmation_status.dart';
import 'transaction_execution_error.dart';
import 'transaction_index.dart';
import 'transaction_memo.dart';
import 'transaction_signature.dart';

part 'transaction_history_entry.freezed.dart';

@freezed
sealed class TransactionHistoryEntry with _$TransactionHistoryEntry {
  const factory TransactionHistoryEntry({
    required TransactionSignature signature,
    required Slot slot,
    TransactionExecutionError? err,
    @Default([]) List<TransactionMemo> memos,
    BlockTime? blockTime,
    TransactionConfirmationStatus? confirmationStatus,
    TransactionIndex? transactionIndex,
  }) = _TransactionHistoryEntry;
}
