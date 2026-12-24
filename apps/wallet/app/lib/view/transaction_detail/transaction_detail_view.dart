import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../shell/account_transactions.dart';
import '../../wallet_account/wallet_account_menu_button.dart';
import 'transaction_detail.dart';
import 'transaction_detail_view_model.dart';
import 'transaction_status_label.dart';

class TransactionDetailView extends ConsumerWidget {
  const TransactionDetailView({super.key, required this.signature});

  static const _toolbarHeight = 64.0;

  final String signature;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(
      transactionDetailViewModelProvider(
        signature,
        historyAddress: AccountTransactionsShell.addressOf(context),
      ),
    );
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;
    final l10n = AppLocalizations.of(context);
    final state = detail.asData?.value;
    final transaction = state?.transaction.asData?.value;
    final version = transaction?.version;
    final meta = transaction?.meta;
    final error = meta == null ? state?.entry.err : meta.err;
    final scaffold = Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        backgroundColor: surface,
        scrolledUnderElevation: 0,
        toolbarHeight: _toolbarHeight,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: Text(
                    l10n.transactionDetailTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (version != null)
                  Text(
                    switch (version) {
                      TransactionVersion.legacy =>
                        l10n.transactionDetailLegacyVersion,
                      TransactionVersion.v0 ||
                      TransactionVersion.v1 => version.name,
                    },
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            if (state != null)
              Row(
                spacing: 4,
                children: [
                  Icon(
                    error == null ? Icons.check : Icons.close,
                    size: 16,
                    color: error == null
                        ? theme.colorScheme.primary
                        : theme.colorScheme.error,
                  ),
                  Flexible(
                    child: DefaultTextStyle.merge(
                      style: theme.textTheme.labelMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      child: TransactionStatusLabel(
                        failed: error != null,
                        confirmationStatus: state.entry.confirmationStatus,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
        actions: [if (!wide) const WalletAccountMenuButton()],
      ),
      body: SafeArea(
        child: switch (detail) {
          AsyncData(value: final state?) => TransactionDetail(
            entry: state.entry,
            error: error,
            transaction: state.transaction,
            accounts: state.accounts,
            instructions: state.instructions,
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
