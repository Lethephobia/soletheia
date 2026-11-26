import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/root.dart';
import '../account_list/account_group_pane.dart';
import '../account_list/account_list_view_model.dart';

class PrivateKeyAccountListView extends ConsumerWidget {
  const PrivateKeyAccountListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(accountListViewModelProvider).entries;
    final accounts = entries.whenData((groups) {
      return groups
          .where((group) => group.mnemonicId == null)
          .firstOrNull
          ?.accounts;
    });
    final l10n = AppLocalizations.of(context);
    return AccountGroupPane(
      title: l10n.privateKeyAccountListTitle,
      accounts: accounts,
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: l10n.privateKeyAccountListImport,
        onPressed: () =>
            const PrivateKeyAccountImportRoute().goRelative(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
