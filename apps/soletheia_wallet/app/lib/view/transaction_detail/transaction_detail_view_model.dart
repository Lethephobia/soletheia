import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../transaction_history/transaction_history_view_model.dart';

part 'transaction_detail_view_model.g.dart';

@riverpod
AsyncValue<TransactionHistoryEntry?> transactionDetailViewModel(
  Ref ref,
  String signature,
) {
  final history = ref.watch(transactionHistoryViewModelProvider);
  if (!history.latest.hasValue) {
    return history.latest.whenData((_) => null);
  }
  final TransactionSignature selected;
  try {
    selected = TransactionSignature.fromBase58(signature);
  } on TransactionSignatureException {
    return const AsyncData(null);
  }
  return AsyncData(
    history.entries.where((entry) => entry.signature == selected).firstOrNull,
  );
}
