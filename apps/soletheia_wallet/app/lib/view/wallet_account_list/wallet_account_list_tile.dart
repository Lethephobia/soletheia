import 'package:application/wallet_account.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/wallet_account_list.dart';
import '../../wallet_account/wallet_account_avatar.dart';
import 'wallet_account_list_view_model.dart';
import 'wallet_account_row_menu.dart';
import 'wallet_account_switch_status.dart';

class WalletAccountListTile extends ConsumerWidget {
  const WalletAccountListTile({
    super.key,
    required this.walletAccount,
    this.supportingText,
    required this.borderRadius,
  });

  final WalletAccount walletAccount;
  final String? supportingText;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(walletAccountListViewModelProvider);
    final colors = Theme.of(context).colorScheme;
    final address = walletAccount.address.toBase58();
    Widget buildTile(Widget trailing, {bool suppressHover = false}) {
      return Material(
        color: colors.surfaceContainerLow,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: WalletAccountAvatar(address: walletAccount.address),
          title: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Tooltip(
              triggerMode: TooltipTriggerMode.manual,
              message: address,
              excludeFromSemantics: true,
              child: Text(
                address,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          subtitle: supportingText == null ? null : Text(supportingText!),
          selected: state.selectedAddress == walletAccount.address,
          hoverColor: suppressHover ? Colors.transparent : null,
          selectedColor: colors.onSecondaryContainer,
          selectedTileColor: colors.secondaryContainer,
          trailing: trailing,
          onTap: state.status == WalletAccountSwitchStatus.selecting
              ? null
              : () async {
                  final selected = await ref
                      .read(walletAccountListViewModelProvider.notifier)
                      .selectWalletAccount(walletAccount.address);
                  if (!context.mounted) return;
                  if (selected) {
                    WalletAccountListRoute.returnToShell(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppLocalizations.of(context)
                              .walletAccountSwitchFailure,
                        ),
                      ),
                    );
                  }
                },
        ),
      );
    }

    return SelectionArea(
      child: WalletAccountRowMenu(
        walletAccount: walletAccount,
        tileBuilder: buildTile,
      ),
    );
  }
}
