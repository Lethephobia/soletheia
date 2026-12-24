import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'transaction_history_view_state.freezed.dart';

@freezed
abstract class TransactionHistoryViewState with _$TransactionHistoryViewState {
  const TransactionHistoryViewState._();

  const factory TransactionHistoryViewState({
    required AsyncValue<TransactionHistoryWindow> latest,
    TransactionHistoryWindow? older,
    ({TransactionSignature signature, TransactionConfirmation confirmation})?
    lastSubmission,
    @Default(false) bool isLoadingOlder,
  }) = _TransactionHistoryViewState;

  List<TransactionHistoryEntry> get entries {
    final head = latest.value?.entries ?? const <TransactionHistoryEntry>[];
    final tail = older?.entries;
    if (tail == null || tail.isEmpty) return head;
    final signatures = {for (final entry in head) entry.signature};
    return [
      ...head,
      for (final entry in tail)
        if (signatures.add(entry.signature)) entry,
    ];
  }

  bool get hasOlder => older?.hasOlder ?? latest.value?.hasOlder ?? false;

  TransactionSignature? get endCursor {
    return older?.endCursor ?? latest.value?.endCursor;
  }
}
