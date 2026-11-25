import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/root.dart';

class AccountListMnemonicMenu extends StatelessWidget {
  const AccountListMnemonicMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          onPressed: () =>
              const MnemonicAccountCreationRoute().goRelative(context),
          child: Text(l10n.accountListCreateAccount),
        ),
        MenuItemButton(
          onPressed: () =>
              const MnemonicAccountImportRoute().goRelative(context),
          child: Text(l10n.accountListImportMnemonic),
        ),
      ],
      builder: (context, controller, child) {
        final toggle = controller.isOpen ? controller.close : controller.open;
        return IconButton(
          tooltip: l10n.accountListAddMnemonic,
          icon: const Icon(Icons.add),
          onPressed: toggle,
        );
      },
    );
  }
}
