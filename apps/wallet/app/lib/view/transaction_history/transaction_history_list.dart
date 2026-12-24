import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account/account_summary_card.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../shell/account_transactions.dart';
import 'transaction_history_tile.dart';
import 'transaction_history_view_model.dart';

class TransactionHistoryList extends ConsumerWidget {
  const TransactionHistoryList({super.key, required this.selectedSignature});

  final String? selectedSignature;

  static const _compactPadding = EdgeInsets.fromLTRB(16, 0, 16, 88);
  static const _footerPadding = EdgeInsets.only(top: 12);
  static const _rowSpacing = 2.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final address = AccountTransactionsShell.addressOf(context);
    final provider = transactionHistoryViewModelProvider(
      historyAddress: address,
    );
    final state = ref.watch(provider);
    final l10n = AppLocalizations.of(context);
    final entries = state.entries;
    final padding = address == null && Bp.of(context) == Bp.compact
        ? _compactPadding
        : ListDetailPanes.listPadding;
    final loading = !state.latest.hasValue;
    final list = CustomScrollView(
      key: const PageStorageKey('transaction-history'),
      primary: false,
      physics: address == null ? null : const AlwaysScrollableScrollPhysics(),
      scrollCacheExtent: const ScrollCacheExtent.viewport(1),
      slivers: [
        if (address != null)
          SliverPadding(
            padding: padding.copyWith(top: 8),
            sliver: SliverToBoxAdapter(
              child: AccountSummaryCard(address: address),
            ),
          ),
        if (loading)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: CircularProgressIndicator(
                semanticsLabel: l10n.transactionHistoryLoading,
              ),
            ),
          )
        else
          SliverPadding(
            padding: padding,
            sliver: SliverMainAxisGroup(
              slivers: [
                if (entries.isEmpty)
                  SliverToBoxAdapter(
                    child: Text(
                      l10n.transactionHistoryEmpty,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  SliverList.separated(
                    itemCount: entries.length,
                    separatorBuilder: (_, _) {
                      return const SizedBox(height: _rowSpacing);
                    },
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return TransactionHistoryTile(
                        key: ValueKey(entry.signature),
                        entry: entry,
                        selected:
                            selectedSignature == entry.signature.toBase58(),
                        isFirst: index == 0,
                        isLast: index == entries.length - 1,
                      );
                    },
                  ),
                if (state.isLoadingOlder)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: _footerPadding,
                      child: Center(
                        child: CircularProgressIndicator(
                          semanticsLabel: l10n.transactionHistoryLoadingOlder,
                        ),
                      ),
                    ),
                  )
                else if (state.hasOlder && state.endCursor != null)
                  SliverLayoutBuilder(
                    builder: (context, constraints) {
                      // This footer enters the cache one viewport before the end.
                      if (constraints.remainingCacheExtent > 0) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (context.mounted) {
                            ref.read(provider.notifier).loadOlder();
                          }
                        });
                      }
                      return const SliverToBoxAdapter();
                    },
                  ),
              ],
            ),
          ),
      ],
    );
    if (address != null) {
      return RefreshIndicator(
        onRefresh: () => ref.read(provider.notifier).refresh(),
        semanticsLabel: l10n.transactionHistoryRefreshing,
        child: list,
      );
    }
    return Column(
      children: [
        if (!loading && state.latest.hasError)
          Padding(
            padding: padding.copyWith(bottom: 12),
            child: LinearProgressIndicator(
              semanticsLabel: l10n.transactionHistoryRefreshing,
            ),
          ),
        Expanded(child: list),
      ],
    );
  }
}
