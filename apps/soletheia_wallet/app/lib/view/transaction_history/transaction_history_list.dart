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
  static const _footerPadding = EdgeInsets.only(top: 12);
  static const _rowSpacing = 2.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(transactionHistoryViewModelProvider);
    final l10n = AppLocalizations.of(context);
    final entries = state.entries;
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    return CustomScrollView(
      key: const PageStorageKey('transaction-history'),
      primary: false,
      slivers: [
        SliverPadding(
          padding: wide ? ListDetailLayout.listPadding : _padding,
          sliver: SliverMainAxisGroup(
            slivers: [
              if (state.latest.hasError)
                SliverToBoxAdapter(
                  child: Text(
                    l10n.transactionHistoryRefreshError,
                    textAlign: TextAlign.center,
                  ),
                ),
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
                    return SelectionArea(
                      key: ValueKey(entry.signature),
                      child: TransactionHistoryTile(
                        entry: entry,
                        selected:
                            selectedSignature == entry.signature.toBase58(),
                        isFirst: index == 0,
                        isLast: index == entries.length - 1,
                      ),
                    );
                  },
                ),
              if (state.hasOlder)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: _footerPadding,
                    child: Column(
                      children: [
                        if (state.loadingOlder.hasError)
                          Text(
                            l10n.transactionHistoryOlderError,
                            textAlign: TextAlign.center,
                          ),
                        if (state.loadingOlder.isLoading)
                          const CircularProgressIndicator()
                        else
                          TextButton(
                            onPressed: ref
                                .read(
                                  transactionHistoryViewModelProvider.notifier,
                                )
                                .loadOlder,
                            child: Text(
                              state.loadingOlder.hasError
                                  ? l10n.transactionHistoryRetry
                                  : l10n.transactionHistoryLoadOlder,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
