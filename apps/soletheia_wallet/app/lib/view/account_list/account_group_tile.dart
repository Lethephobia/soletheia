import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account/account_avatar.dart';
import '../../l10n.dart';
import '../../routing/account_list.dart';
import 'account_list_entry.dart';
import 'account_list_view_model.dart';
import 'account_switch_status.dart';

class AccountGroupTile extends ConsumerWidget {
  const AccountGroupTile({
    super.key,
    required this.entry,
    required this.borderRadius,
    required this.selectedMnemonicId,
    required this.privateKeysOpen,
  });

  final AccountListEntry entry;
  final BorderRadius borderRadius;
  final String? selectedMnemonicId;
  final bool privateKeysOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = entry.mnemonicId;
    final mnemonicId = id == null ? null : base58.encode(id.bytes);
    final selected = mnemonicId == null
        ? privateKeysOpen
        : selectedMnemonicId == mnemonicId;
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final address = id == null ? null : entry.accounts.first.address;
    final selecting = ref.watch(
      accountListViewModelProvider.select(
        (state) => state.status == AccountSwitchStatus.selecting,
      ),
    );
    final title = address == null
        ? l10n.accountListPrivateKeysTitle
        : base58.encode(address.bytes);
    return SelectionArea(
      child: Material(
        color: colors.surfaceContainerLow,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          selected: selected,
          selectedColor: colors.onSecondaryContainer,
          selectedTileColor: colors.secondaryContainer,
          leading: address == null
              ? const Icon(Icons.key_outlined)
              : AccountAvatar(address: address),
          title: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Tooltip(
              message: title,
              excludeFromSemantics: true,
              triggerMode: TooltipTriggerMode.manual,
              child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
          subtitle: Text(
            id == null
                ? l10n.accountListPrivateKeyCount(entry.accounts.length)
                : l10n.accountListMnemonicCount(entry.accounts.length),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: selecting
              ? null
              : () {
                  if (!selected) {
                    ref
                        .read(accountListViewModelProvider.notifier)
                        .clearSelection();
                  }
                  AccountListRoute.open(context, mnemonicId: mnemonicId);
                },
        ),
      ),
    );
  }
}
