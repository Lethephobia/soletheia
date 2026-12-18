import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import 'transaction_history_tile.dart';
import 'transaction_history_view_model.dart';

class TransactionHistoryList extends ConsumerWidget {
  const TransactionHistoryList({super.key, required this.selectedSignature});

  final String? selectedSignature;

  static const _padding = EdgeInsets.all(16);
  static const _compactPadding = EdgeInsets.fromLTRB(16, 16, 16, 88);
  static const _footerPadding = EdgeInsets.only(top: 12);
  static const _rowSpacing = 2.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(transactionHistoryViewModelProvider);
    final l10n = AppLocalizations.of(context);
    final entries = state.entries;
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final padding = switch (Bp.of(context)) {
      Bp.compact => _compactPadding,
      _ when wide => ListDetailPanes.listPadding,
      _ => _padding,
    };
    final refreshing = state.latest.hasError;
    final list = CustomScrollView(
      key: const PageStorageKey('transaction-history'),
      primary: false,
      scrollCacheExtent: const ScrollCacheExtent.viewport(1),
      slivers: [
        SliverPadding(
          padding: refreshing ? padding.copyWith(top: 0) : padding,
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
                      selected: selectedSignature == entry.signature.toBase58(),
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
                          ref
                              .read(
                                transactionHistoryViewModelProvider.notifier,
                              )
                              .loadOlder();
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
    return Column(
      children: [
        if (refreshing)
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
