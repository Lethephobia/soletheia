import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../wallet_account/wallet_account_menu_button.dart';
import 'transaction_history_list.dart';
import 'transaction_history_view_model.dart';

class TransactionHistoryView extends ConsumerWidget {
  const TransactionHistoryView({super.key, this.selectedSignature});

  final String? selectedSignature;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final latest = ref.watch(
      transactionHistoryViewModelProvider.select((state) => state.latest),
    );
    final l10n = AppLocalizations.of(context);
    final body = switch (latest) {
      AsyncData() || AsyncError(hasValue: true) => TransactionHistoryList(
        selectedSignature: selectedSignature,
      ),
      AsyncError() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.transactionHistoryLoadError, textAlign: TextAlign.center),
            TextButton(
              onPressed: ref
                  .read(transactionHistoryViewModelProvider.notifier)
                  .retry,
              child: Text(l10n.transactionHistoryRetry),
            ),
          ],
        ),
      ),
      AsyncLoading() => const Center(child: CircularProgressIndicator()),
    };
    if (PaneBreakpoint.of(context).isAtLeast(Bp.expanded)) return body;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: const [WalletAccountMenuButton()],
        title: Text(l10n.transactionHistoryTitle),
      ),
      body: SafeArea(child: body),
    );
  }
}
