import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'account_list_add_menu.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import 'account_list_section.dart';
import 'account_list_view_model.dart';

class AccountListView extends ConsumerWidget {
  static const _fabClearance = 88.0;
  static const _bottomPadding = 16.0;

  const AccountListView({super.key, this.selectedMnemonicId});

  final String? selectedMnemonicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(accountListViewModelProvider);
    final l10n = AppLocalizations.of(context);
    final isTwoPane = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    return Scaffold(
      appBar: isTwoPane
          ? null
          : AppBar(
              leading: BackButton(onPressed: () => context.pop()),
              title: Text(l10n.accountListTitle),
            ),
      floatingActionButton: isTwoPane
          ? null
          : const AccountListAddMenu.floating(),
      body: SafeArea(
        child: switch (state.entries) {
          AsyncData(:final value) => CustomScrollView(
            primary: isTwoPane ? false : null,
            slivers: [
              for (final (title, entries) in [
                (
                  l10n.accountListMnemonicsTitle,
                  value
                      .where(
                        (entry) =>
                            entry.representative.mnemonicDerivation != null,
                      )
                      .toList(),
                ),
                (
                  l10n.accountListPrivateKeysTitle,
                  value
                      .where(
                        (entry) =>
                            entry.representative.mnemonicDerivation == null,
                      )
                      .toList(),
                ),
              ])
                if (entries.isNotEmpty)
                  AccountListSection(
                    title: title,
                    entries: entries,
                    selectedMnemonicId: selectedMnemonicId,
                  ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: isTwoPane ? _bottomPadding : _fabClearance,
                ),
              ),
            ],
          ),
          AsyncError() => Center(child: Text(l10n.accountsLoadFailure)),
          AsyncLoading() => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}
