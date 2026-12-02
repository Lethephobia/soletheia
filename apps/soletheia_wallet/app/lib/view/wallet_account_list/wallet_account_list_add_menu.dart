import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../fab_menu.dart';
import '../../l10n.dart';
import '../../routing/root.dart';
import 'wallet_account_list_view_model.dart';

class WalletAccountListAddMenu extends ConsumerWidget {
  const WalletAccountListAddMenu({super.key, this.mnemonicId});

  final String? mnemonicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canDerive =
        mnemonicId != null &&
        ref.watch(
          walletAccountListViewModelProvider.select((state) {
            return state.entries.asData?.value.any(
                  (entry) => entry.encodedMnemonicId == mnemonicId,
                ) ??
                false;
          }),
        );
    return FabMenu(
      key: ValueKey(mnemonicId),
      tooltip: l10n.walletAccountListAddAccount,
      actions: [
        (
          label: l10n.walletAccountListCreateAccount,
          icon: Icons.add,
          onPressed: () =>
              const MnemonicWalletAccountCreationRoute().goRelative(context),
        ),
        (
          label: l10n.walletAccountListImportMnemonic,
          icon: Icons.text_snippet_outlined,
          onPressed: () =>
              const MnemonicWalletAccountImportRoute().goRelative(context),
        ),
        (
          label: l10n.walletAccountListImportPrivateKey,
          icon: Icons.key_outlined,
          onPressed: () =>
              const PrivateKeyWalletAccountImportRoute().goRelative(context),
        ),
        if (canDerive)
          (
            label: l10n.mnemonicWalletAccountListDeriveAccount,
            icon: Icons.account_tree_outlined,
            onPressed: () => const MnemonicWalletAccountDerivationRoute()
                .goRelative(context),
          ),
      ],
    );
  }
}
