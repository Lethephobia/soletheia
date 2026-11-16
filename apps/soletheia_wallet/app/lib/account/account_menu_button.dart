import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../responsive.dart';
import '../routing/account_list.dart';
import '../routing/root.dart';
import '../view/account_list/account_list_view_model.dart';
import 'account_avatar.dart';
import 'accounts.dart';
import 'current_account_address.dart';

class AccountMenuButton extends ConsumerWidget {
  const AccountMenuButton({super.key});

  static const _sheetMinimumPadding = EdgeInsets.only(bottom: 16);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final address = ref.watch(currentAccountAddressProvider).value;
    if (address == null) return const SizedBox.shrink();
    final encoded = base58.encode(address.bytes);
    final l10n = AppLocalizations.of(context);
    final shortAddress =
        '${encoded.substring(0, 6)}…${encoded.substring(encoded.length - 6)}';
    void openClusterSwitch() => const ClusterSwitchRoute().goRelative(context);

    void openAccountList() {
      final current = ref.read(currentAccountAddressProvider).value;
      final account = ref
          .read(accountsProvider)
          .value
          ?.where((item) => item.address == current)
          .firstOrNull;
      final id = account?.mnemonicDerivation?.mnemonicId;
      ref.invalidate(accountListViewModelProvider);
      AccountListRoute.open(
        context,
        mnemonicId: id == null ? null : base58.encode(id.bytes),
      );
    }

    if (Bp.of(context) == Bp.compact) {
      return IconButton(
        tooltip: l10n.accountMenuLabel,
        icon: AccountAvatar(address: address),
        onPressed: () async {
          final action = await showModalBottomSheet<VoidCallback>(
            context: context,
            useRootNavigator: true,
            showDragHandle: true,
            builder: (sheetContext) {
              void select(VoidCallback action) {
                Navigator.pop(sheetContext, action);
              }

              return SafeArea(
                top: false,
                minimum: _sheetMinimumPadding,
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    ListTile(enabled: false, title: Text(shortAddress)),
                    ListTile(
                      leading: const Icon(Icons.swap_horiz),
                      title: Text(l10n.switchAccountLabel),
                      onTap: () => select(openAccountList),
                    ),
                    ListTile(
                      leading: const Icon(Icons.hub_outlined),
                      title: Text(l10n.switchClusterLabel),
                      onTap: () => select(openClusterSwitch),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.settings_outlined),
                      title: Text(l10n.accountMenuSettingsLabel),
                      onTap: () => select(
                        () => const SettingsRoute().goRelative(context),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
          if (context.mounted) action?.call();
        },
      );
    }
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(onPressed: null, child: Text(shortAddress)),
        MenuItemButton(
          onPressed: openAccountList,
          leadingIcon: const Icon(Icons.swap_horiz),
          child: Text(l10n.switchAccountLabel),
        ),
        MenuItemButton(
          onPressed: openClusterSwitch,
          leadingIcon: const Icon(Icons.hub_outlined),
          child: Text(l10n.switchClusterLabel),
        ),
        const Divider(),
        MenuItemButton(
          onPressed: () => const SettingsRoute().goRelative(context),
          leadingIcon: const Icon(Icons.settings_outlined),
          child: Text(l10n.accountMenuSettingsLabel),
        ),
      ],
      builder: (context, controller, child) {
        return IconButton(
          tooltip: l10n.accountMenuLabel,
          icon: AccountAvatar(address: address),
          onPressed: () {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
            }
          },
        );
      },
    );
  }
}
