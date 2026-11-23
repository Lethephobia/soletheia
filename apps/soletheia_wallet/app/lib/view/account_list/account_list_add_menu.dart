import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../routing/root.dart';

class AccountListAddMenu extends StatelessWidget {
  const AccountListAddMenu({super.key}) : _floating = false;

  const AccountListAddMenu.floating({super.key}) : _floating = true;

  final bool _floating;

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
        MenuItemButton(
          onPressed: () =>
              const PrivateKeyAccountImportRoute().goRelative(context),
          child: Text(l10n.accountListImportPrivateKey),
        ),
      ],
      builder: (context, controller, child) {
        final toggle = controller.isOpen ? controller.close : controller.open;
        if (_floating) {
          // Migrate the single-pane menu to the M3 Expressive FAB menu once
          // Flutter ships it: https://github.com/flutter/flutter/issues/184939
          if (PaneBreakpoint.of(context) == Bp.medium) {
            return FloatingActionButton.extended(
              heroTag: null,
              tooltip: l10n.accountListAddAccount,
              onPressed: toggle,
              icon: const Icon(Icons.add),
              label: Text(l10n.accountListAddAccount),
            );
          }
          return FloatingActionButton(
            heroTag: null,
            tooltip: l10n.accountListAddAccount,
            onPressed: toggle,
            child: const Icon(Icons.add),
          );
        }
        return IconButton(
          tooltip: l10n.accountListAddAccount,
          icon: const Icon(Icons.add),
          onPressed: toggle,
        );
      },
    );
  }
}
