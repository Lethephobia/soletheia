import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../shell/account_transactions.dart';
import '../../wallet_account/wallet_account_menu_button.dart';
import 'transaction_logs_view_model.dart';

class TransactionLogsView extends ConsumerWidget {
  const TransactionLogsView({
    super.key,
    required this.signature,
    this.position,
  });

  final String signature;
  final String? position;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(
      transactionLogsViewModelProvider(
        signature,
        position: position,
        historyAddress: AccountTransactionsShell.addressOf(context),
      ),
    );
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;
    final style = theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace');
    final scaffold = Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        title: Text(l10n.transactionLogsTitle),
        backgroundColor: surface,
        scrolledUnderElevation: 0,
        actions: wide ? null : const [WalletAccountMenuButton()],
      ),
      body: SafeArea(
        child: switch (result) {
          AsyncData(value: final logs) when logs.isNotEmpty => CustomScrollView(
            primary: false,
            scrollBehavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: DecoratedSliver(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  sliver: SliverPadding(
                    padding: const EdgeInsets.all(12),
                    sliver: SliverCrossAxisGroup(
                      slivers: [
                        SliverCrossAxisExpanded(
                          flex: 1,
                          sliver: SliverList.builder(
                            itemCount: logs.length,
                            itemBuilder: (context, index) =>
                                Text(logs[index], style: style),
                          ),
                        ),
                        SliverConstrainedCrossAxis(
                          maxExtent: kMinInteractiveDimension,
                          sliver: SliverToBoxAdapter(
                            child: SizedBox(
                              height: 80,
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: IconButton(
                                  tooltip: l10n.transactionLogsCopy,
                                  icon: const Icon(Icons.copy),
                                  onPressed: () => _copy(context, logs),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          AsyncLoading() || AsyncError(retrying: true) => Center(
            child: CircularProgressIndicator(
              semanticsLabel: l10n.transactionDetailLoading,
            ),
          ),
          _ => Center(child: Text(l10n.transactionLogsUnavailable)),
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

  Future<void> _copy(BuildContext context, List<String> logs) async {
    final l10n = AppLocalizations.of(context);
    var message = l10n.transactionLogsCopied;
    try {
      await Clipboard.setData(ClipboardData(text: logs.join('\n')));
    } on PlatformException {
      message = l10n.transactionLogsCopyFailure;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }
}
