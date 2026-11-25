import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../routing/root.dart';
import 'account_list_mnemonic_menu.dart';
import 'account_list_section.dart';
import 'account_list_view_model.dart';

class AccountListView extends ConsumerWidget {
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
      body: SafeArea(
        child: switch (state.entries) {
          AsyncData(:final value) => CustomScrollView(
            primary: isTwoPane ? false : null,
            slivers: [
              AccountListSection(
                title: l10n.accountListMnemonicsTitle,
                action: const AccountListMnemonicMenu(),
                entries: value
                    .where(
                      (entry) =>
                          entry.representative.mnemonicDerivation != null,
                    )
                    .toList(),
                selectedMnemonicId: selectedMnemonicId,
              ),
              AccountListSection(
                title: l10n.accountListPrivateKeysTitle,
                action: IconButton(
                  tooltip: l10n.accountListImportPrivateKey,
                  icon: const Icon(Icons.add),
                  onPressed: () =>
                      const PrivateKeyAccountImportRoute().goRelative(context),
                ),
                entries: value
                    .where(
                      (entry) =>
                          entry.representative.mnemonicDerivation == null,
                    )
                    .toList(),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: _bottomPadding)),
            ],
          ),
          AsyncError() => Center(child: Text(l10n.accountsLoadFailure)),
          AsyncLoading() => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}
