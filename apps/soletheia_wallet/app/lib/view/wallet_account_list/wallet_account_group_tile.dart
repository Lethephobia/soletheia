import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/wallet_account_list.dart';
import '../../wallet_account/wallet_account_avatar.dart';
import 'wallet_account_list_entry.dart';
import 'wallet_account_list_view_model.dart';
import 'wallet_account_switch_status.dart';

class WalletAccountGroupTile extends ConsumerWidget {
  const WalletAccountGroupTile({
    super.key,
    required this.entry,
    required this.borderRadius,
    required this.selectedMnemonicId,
    required this.privateKeysOpen,
  });

  final WalletAccountListEntry entry;
  final BorderRadius borderRadius;
  final String? selectedMnemonicId;
  final bool privateKeysOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = entry.mnemonicId;
    final mnemonicId = entry.encodedMnemonicId;
    final selected = mnemonicId == null
        ? privateKeysOpen
        : selectedMnemonicId == mnemonicId;
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final address = id == null ? null : entry.walletAccounts.first.address;
    final selecting = ref.watch(
      walletAccountListViewModelProvider.select(
        (state) => state.status == WalletAccountSwitchStatus.selecting,
      ),
    );
    final title = address == null
        ? l10n.walletAccountListPrivateKeysTitle
        : address.toBase58();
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
              : WalletAccountAvatar(address: address),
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
                ? l10n.walletAccountListPrivateKeyCount(
                    entry.walletAccounts.length,
                  )
                : l10n.walletAccountListMnemonicCount(
                    entry.walletAccounts.length,
                  ),
          ),
          onTap: selecting
              ? null
              : () {
                  if (!selected) {
                    ref
                        .read(walletAccountListViewModelProvider.notifier)
                        .clearSelection();
                  }
                  WalletAccountListRoute.open(context, mnemonicId: mnemonicId);
                },
        ),
      ),
    );
  }
}
