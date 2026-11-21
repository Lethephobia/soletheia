import 'package:application/account.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account/account_avatar.dart';
import '../../l10n.dart';
import '../../routing/account_list.dart';
import 'account_switch_status.dart';
import 'account_list_view_model.dart';
import 'account_row_menu.dart';

class AccountListTile extends ConsumerWidget {
  const AccountListTile({
    super.key,
    required this.account,
    this.supportingText,
    required this.color,
    required this.borderRadius,
    this.groupId,
    this.isOpen = false,
  });

  final Account account;
  final String? supportingText;
  final Color color;
  final BorderRadius borderRadius;
  final String? groupId;
  final bool isOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(accountListViewModelProvider);
    final colors = Theme.of(context).colorScheme;
    final address = base58.encode(account.address.bytes);
    Widget buildTile(Widget trailing, {bool suppressHover = false}) {
      return Material(
        color: color,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: AccountAvatar(address: account.address),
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
          selected: groupId == null
              ? state.selectedAddress == account.address
              : isOpen,
          hoverColor: suppressHover ? Colors.transparent : null,
          selectedColor: colors.onSecondaryContainer,
          selectedTileColor: colors.secondaryContainer,
          trailing: trailing,
          onTap: state.status == AccountSwitchStatus.selecting
              ? null
              : () async {
                  if (groupId case final id?) {
                    if (!isOpen) {
                      ref
                          .read(accountListViewModelProvider.notifier)
                          .clearSelection();
                    }
                    AccountListRoute.open(context, mnemonicId: id);
                    return;
                  }
                  final selected = await ref
                      .read(accountListViewModelProvider.notifier)
                      .selectAccount(account.address);
                  if (!context.mounted) return;
                  if (selected) {
                    AccountListRoute.returnToShell(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppLocalizations.of(context).accountSwitchFailure,
                        ),
                      ),
                    );
                  }
                },
        ),
      );
    }

    return SelectionArea(
      child: groupId == null
          ? AccountRowMenu(account: account, tileBuilder: buildTile)
          : buildTile(const Icon(Icons.chevron_right)),
    );
  }
}
