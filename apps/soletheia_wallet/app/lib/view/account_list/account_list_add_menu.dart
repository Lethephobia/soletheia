import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../routing/root.dart';

class AccountListAddMenu extends StatelessWidget {
  const AccountListAddMenu({super.key});

  static const _sheetMinimumPadding = EdgeInsets.only(bottom: 16);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final actions = <({String label, VoidCallback onPressed})>[
      (
        label: l10n.accountListCreateAccount,
        onPressed: () =>
            const MnemonicAccountCreationRoute().goRelative(context),
      ),
      (
        label: l10n.accountListImportMnemonic,
        onPressed: () => const MnemonicAccountImportRoute().goRelative(context),
      ),
      (
        label: l10n.accountListImportPrivateKey,
        onPressed: () =>
            const PrivateKeyAccountImportRoute().goRelative(context),
      ),
    ];
    if (Bp.of(context) == Bp.compact) {
      return IconButton(
        tooltip: l10n.accountListAddAccount,
        icon: const Icon(Icons.add),
        onPressed: () async {
          final selected = await showModalBottomSheet<VoidCallback>(
            context: context,
            useRootNavigator: true,
            showDragHandle: true,
            builder: (sheetContext) {
              return SafeArea(
                top: false,
                minimum: _sheetMinimumPadding,
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final action in actions)
                      ListTile(
                        title: Text(action.label),
                        onTap: () =>
                            Navigator.pop(sheetContext, action.onPressed),
                      ),
                  ],
                ),
              );
            },
          );
          if (context.mounted) selected?.call();
        },
      );
    }
    return MenuAnchor(
      menuChildren: [
        for (final action in actions)
          MenuItemButton(
            onPressed: action.onPressed,
            child: Text(action.label),
          ),
      ],
      builder: (context, controller, child) {
        final toggle = controller.isOpen ? controller.close : controller.open;
        return IconButton(
          tooltip: l10n.accountListAddAccount,
          icon: const Icon(Icons.add),
          onPressed: toggle,
        );
      },
    );
  }
}
