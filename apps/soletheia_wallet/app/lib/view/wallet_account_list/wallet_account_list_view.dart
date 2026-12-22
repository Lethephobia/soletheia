import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../vanity_search.dart';
import 'vanity_search_tile.dart';
import 'wallet_account_group_tile.dart';
import 'wallet_account_list_actions.dart';
import 'wallet_account_list_view_model.dart';

class WalletAccountListView extends ConsumerWidget {
  static const _listPadding = EdgeInsets.only(top: 8, bottom: 16);
  static const _actionGap = 16.0;
  static const _groupGap = 8.0;
  static const _tileGap = 2.0;
  static const _outerCorner = Radius.circular(16);

  const WalletAccountListView({
    super.key,
    this.selectedMnemonicId,
    this.privateKeysOpen = false,
    this.vanitySearchOpen = false,
  });

  final String? selectedMnemonicId;
  final bool privateKeysOpen;
  final bool vanitySearchOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(walletAccountListViewModelProvider);
    final searching = ref.watch(
      vanitySearchViewModelProvider.select((s) => s.backgroundSearch != null),
    );
    final firstGroup = searching ? 2 : 1;
    final l10n = AppLocalizations.of(context);
    final isTwoPane = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    return Scaffold(
      appBar: isTwoPane
          ? null
          : AppBar(
              leading: BackButton(onPressed: () => context.pop()),
              title: Text(l10n.walletAccountListTitle),
            ),
      body: SafeArea(
        child: switch (state.entries) {
          AsyncData(:final value) => ListView.separated(
            padding: _listPadding,
            primary: isTwoPane ? false : null,
            itemCount: value.length + firstGroup,
            separatorBuilder: (_, index) {
              if (index == 0) return const SizedBox(height: _actionGap);
              if (index < firstGroup) return const SizedBox(height: _groupGap);
              final nextIsMnemonic =
                  value[index + 1 - firstGroup].mnemonicId != null;
              return SizedBox(height: nextIsMnemonic ? _tileGap : _groupGap);
            },
            itemBuilder: (context, position) {
              if (position == 0) {
                return const WalletAccountPaneBody(
                  child: WalletAccountListActions(),
                );
              }
              if (position < firstGroup) {
                return WalletAccountPaneBody(
                  child: VanitySearchTile(selected: vanitySearchOpen),
                );
              }
              final index = position - firstGroup;
              final isPrivateKeys = value[index].mnemonicId == null;
              final roundBottom =
                  index == value.length - 1 ||
                  value[index + 1].mnemonicId == null;
              return WalletAccountPaneBody(
                child: WalletAccountGroupTile(
                  entry: value[index],
                  borderRadius: BorderRadius.vertical(
                    top: index == 0 || isPrivateKeys
                        ? _outerCorner
                        : Radius.zero,
                    bottom: roundBottom ? _outerCorner : Radius.zero,
                  ),
                  selectedMnemonicId: selectedMnemonicId,
                  privateKeysOpen: privateKeysOpen,
                ),
              );
            },
          ),
          AsyncError() || AsyncLoading() => Center(
            child: CircularProgressIndicator(
              semanticsLabel: l10n.walletAccountsLoading,
            ),
          ),
        },
      ),
    );
  }
}
