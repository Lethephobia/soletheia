import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../responsive.dart';
import '../routing/root.dart';
import '../routing/wallet_account_list.dart';
import '../view/wallet_account_list/wallet_account_list_view_model.dart';
import 'current_wallet_account_address.dart';
import 'wallet_account_avatar.dart';
import 'wallet_account_menu_group.dart';
import 'wallet_account_menu_header.dart';
import 'wallet_accounts.dart';

class WalletAccountMenuButton extends ConsumerWidget {
  const WalletAccountMenuButton({super.key});

  static const _outerRadius = Radius.circular(16);
  static const _headerShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: _outerRadius),
  );
  static const _settingsShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(bottom: _outerRadius),
  );
  static const _groupGap = SizedBox(height: 4);
  static const _menuMaxWidth = 280.0;
  static const _sheetHeaderPadding = EdgeInsets.symmetric(horizontal: 16);
  static const _sheetMinimumPadding = EdgeInsets.only(bottom: 16);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final address = ref.watch(currentWalletAccountAddressProvider).value;
    if (address == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    void openClusterSwitch() => const ClusterSwitchRoute().goRelative(context);

    void openWalletAccountList() {
      final current = ref.read(currentWalletAccountAddressProvider).value;
      final walletAccount = ref
          .read(walletAccountsProvider)
          .value
          ?.where((item) => item.address == current)
          .firstOrNull;
      final id = walletAccount?.mnemonicDerivation?.mnemonicId;
      ref.invalidate(walletAccountListViewModelProvider);
      WalletAccountListRoute.open(
        context,
        mnemonicId: id == null ? null : base58.encode(id.bytes),
      );
    }

    if (Bp.of(context) == Bp.compact) {
      return IconButton(
        tooltip: l10n.walletAccountMenuLabel,
        icon: WalletAccountAvatar(address: address),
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
                    Padding(
                      padding: _sheetHeaderPadding,
                      child: WalletAccountMenuHeader(address: address),
                    ),
                    _groupGap,
                    ListTile(
                      leading: const Icon(Icons.swap_horiz),
                      title: Text(l10n.switchWalletAccountLabel),
                      onTap: () => select(openWalletAccountList),
                    ),
                    ListTile(
                      leading: const Icon(Icons.hub_outlined),
                      title: Text(l10n.switchClusterLabel),
                      onTap: () => select(openClusterSwitch),
                    ),
                    _groupGap,
                    ListTile(
                      leading: const Icon(Icons.settings_outlined),
                      title: Text(l10n.walletAccountMenuSettingsLabel),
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
      crossAxisUnconstrained: false,
      style: const MenuStyle(
        maximumSize: WidgetStatePropertyAll(
          Size(_menuMaxWidth, double.infinity),
        ),
        backgroundColor: WidgetStatePropertyAll(Colors.transparent),
        elevation: WidgetStatePropertyAll(0),
        padding: WidgetStatePropertyAll(EdgeInsets.zero),
      ),
      menuChildren: [
        WalletAccountMenuHeader(
          address: address,
          shape: _headerShape,
          color: Theme.of(context).colorScheme.surfaceContainerLow,
        ),
        _groupGap,
        WalletAccountMenuGroup(
          children: [
            MenuItemButton(
              onPressed: openWalletAccountList,
              leadingIcon: const Icon(Icons.swap_horiz),
              child: Text(l10n.switchWalletAccountLabel),
            ),
            MenuItemButton(
              onPressed: openClusterSwitch,
              leadingIcon: const Icon(Icons.hub_outlined),
              child: Text(l10n.switchClusterLabel),
            ),
          ],
        ),
        _groupGap,
        WalletAccountMenuGroup(
          shape: _settingsShape,
          children: [
            MenuItemButton(
              onPressed: () => const SettingsRoute().goRelative(context),
              leadingIcon: const Icon(Icons.settings_outlined),
              child: Text(l10n.walletAccountMenuSettingsLabel),
            ),
          ],
        ),
      ],
      builder: (context, controller, child) {
        return IconButton(
          tooltip: l10n.walletAccountMenuLabel,
          icon: WalletAccountAvatar(address: address),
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
