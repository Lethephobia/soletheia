import 'package:application/transaction.dart';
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

  static const _toolbarHeight = 64.0;

  final String signature;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(transactionDetailViewModelProvider(signature));
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;
    final l10n = AppLocalizations.of(context);
    final version = detail.asData?.value?.transaction.asData?.value?.version;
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
            Text(
              l10n.transactionDetailTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (version != null)
              Text(
                switch (version) {
                  TransactionVersion.legacy =>
                    l10n.transactionDetailLegacyVersion,
                  TransactionVersion.v0 ||
                  TransactionVersion.v1 => version.name,
                },
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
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
