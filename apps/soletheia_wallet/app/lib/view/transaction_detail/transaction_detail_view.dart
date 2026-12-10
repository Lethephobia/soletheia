import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../transaction/transaction_logs_button.dart';
import '../../wallet_account/wallet_account_menu_button.dart';
import 'transaction_detail.dart';
import 'transaction_detail_view_model.dart';

class TransactionDetailView extends ConsumerWidget {
  const TransactionDetailView({super.key, required this.signature});

  final String signature;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(transactionDetailViewModelProvider(signature));
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final surface = Theme.of(context).colorScheme.surface;
    final l10n = AppLocalizations.of(context);
    final scaffold = Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        backgroundColor: surface,
        scrolledUnderElevation: 0,
        title: Text(l10n.transactionDetailTitle),
        actions: [
          TransactionLogsButton(signature: signature),
          if (!wide) const WalletAccountMenuButton(),
        ],
      ),
      body: SafeArea(
        child: switch (detail) {
          AsyncData(value: final state?) => TransactionDetail(
            entry: state.entry,
            transaction: state.transaction,
            instructions: state.instructions,
            tokenBalanceChanges: state.tokenBalanceChanges,
            tokenSymbols: state.tokenSymbols,
          ),
          AsyncData() => Center(child: Text(l10n.transactionDetailUnavailable)),
          AsyncLoading() || AsyncError() =>
            wide
                ? const SizedBox.shrink()
                : Center(
                    child: CircularProgressIndicator(
                      semanticsLabel: l10n.transactionHistoryLoading,
                    ),
                  ),
        },
      ),
    );
    if (!wide) return scaffold;
    return Card.filled(
      color: surface,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: scaffold,
    );
  }
}
