import 'package:application/mnemonic.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/root.dart';
import '../../secret_export.dart';
import '../wallet_account_list/wallet_account_group_pane.dart';
import 'mnemonic_export_dialog.dart';
import 'mnemonic_wallet_account_list_view_model.dart';

class MnemonicWalletAccountListView extends ConsumerWidget {
  const MnemonicWalletAccountListView({super.key, required this.mnemonicId});

  final String mnemonicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = mnemonicWalletAccountListViewModelProvider(mnemonicId);
    final group = ref.watch(provider);
    final id = group.asData?.value?.mnemonicId;
    final l10n = AppLocalizations.of(context);
    void deriveWalletAccount() {
      const MnemonicWalletAccountDerivationRoute().goRelative(context);
    }

    return WalletAccountGroupPane(
      title: l10n.mnemonicWalletAccountListTitle,
      emptyLabel: l10n.mnemonicWalletAccountListNotFound,
      walletAccounts: group.whenData((entry) => entry?.walletAccounts),
      floatingActionButton: id == null
          ? null
          : FloatingActionButton(
              heroTag: null,
              tooltip: l10n.mnemonicWalletAccountListDeriveAccount,
              onPressed: deriveWalletAccount,
              child: const Icon(Icons.add),
            ),
      actions: [
        SecretExportMenuButton<Mnemonic>(
          key: ValueKey(mnemonicId),
          label: l10n.mnemonicWalletAccountListExportMnemonic,
          dialogBuilder: (context, mnemonic) =>
              MnemonicExportDialog(mnemonic: mnemonic),
          export: id == null
              ? null
              : () => ref.read(provider.notifier).exportMnemonic(id),
        ),
      ],
    );
  }
}
