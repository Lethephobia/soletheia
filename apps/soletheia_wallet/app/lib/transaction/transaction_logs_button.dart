import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../routing/transaction_history.dart';
import '../view/transaction_logs/transaction_logs_view_model.dart';

class TransactionLogsButton extends ConsumerWidget {
  const TransactionLogsButton({
    super.key,
    required this.signature,
    this.position,
  });

  final String signature;
  final String? position;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final available = ref.watch(
      transactionLogsViewModelProvider(
        signature,
        position: position,
      ).select((result) => result.value?.isNotEmpty ?? false),
    );
    if (!available) return const SizedBox.shrink();
    return IconButton(
      tooltip: AppLocalizations.of(context).transactionViewLogs,
      icon: const Icon(Icons.terminal),
      onPressed: () => const TransactionLogsRoute().goRelative(context),
    );
  }
}
