import 'package:application/account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../transaction_detail/transaction_detail_view_model.dart';

part 'transaction_logs_view_model.g.dart';

@riverpod
AsyncValue<List<String>> transactionLogsViewModel(
  Ref ref,
  String signature, {
  String? position,
  AccountAddress? historyAddress,
}) {
  final detail = ref.watch(
    transactionDetailViewModelProvider(
      signature,
      historyAddress: historyAddress,
    ),
  );
  final state = detail.asData?.value;
  if (state == null) return detail.whenData((_) => const <String>[]);
  return state.transaction.whenData((transaction) {
    final meta = transaction?.meta;
    final logs = meta?.logMessages;
    if (meta == null || logs == null) return const <String>[];
    if (position == null) return logs;
    final item = state.instructions
        .where((item) => item.position == position)
        .firstOrNull;
    if (item == null) return const <String>[];
    final range = meta.instructionLogRanges[(item.index, item.innerIndex)];
    return range?.messages(logs) ?? const <String>[];
  });
}
