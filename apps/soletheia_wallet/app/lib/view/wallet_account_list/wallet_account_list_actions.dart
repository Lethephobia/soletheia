import 'package:material_ui/material_ui.dart';

import '../../button_group.dart';
import '../../l10n.dart';
import '../../routing/root.dart';

class WalletAccountListActions extends StatelessWidget {
  const WalletAccountListActions({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TonalSplitButton(
      icon: Icons.add,
      label: l10n.walletAccountListCreateAccount,
      onPressed: () =>
          const MnemonicWalletAccountCreationRoute().goRelative(context),
      menuTooltip: l10n.walletAccountListImport,
      menuActions: [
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
      ],
    );
  }
}
