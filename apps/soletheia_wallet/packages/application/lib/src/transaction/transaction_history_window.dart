import 'package:freezed_annotation/freezed_annotation.dart';

import 'transaction_history_entry.dart';
import 'transaction_signature.dart';

part 'transaction_history_window.freezed.dart';

/// An ordered range of signatures, newest first. Cursors exclude the entry
/// itself when used to fetch an adjacent window.
@freezed
sealed class TransactionHistoryWindow with _$TransactionHistoryWindow {
  const TransactionHistoryWindow._();

  const factory TransactionHistoryWindow({
    required List<TransactionHistoryEntry> entries,
    required bool hasOlder,
    required bool hasNewer,
  }) = _TransactionHistoryWindow;

  TransactionSignature? get startCursor => entries.firstOrNull?.signature;
  TransactionSignature? get endCursor => entries.lastOrNull?.signature;
}
