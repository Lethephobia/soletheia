import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/root.dart';
import '../wallet_account_list/wallet_account_group_pane.dart';
import 'private_key_wallet_account_list_view_model.dart';

class PrivateKeyWalletAccountListView extends ConsumerWidget {
  const PrivateKeyWalletAccountListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletAccounts = ref.watch(
      privateKeyWalletAccountListViewModelProvider,
    );
    final l10n = AppLocalizations.of(context);
    return WalletAccountGroupPane(
      title: l10n.privateKeyWalletAccountListTitle,
      walletAccounts: walletAccounts,
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: l10n.privateKeyWalletAccountListImport,
        onPressed: () =>
            const PrivateKeyWalletAccountImportRoute().goRelative(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
