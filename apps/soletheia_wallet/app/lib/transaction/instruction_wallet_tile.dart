import 'package:application/account.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:material_ui/material_ui.dart';

import '../account.dart';
import '../l10n.dart';

class InstructionWalletTile extends StatelessWidget {
  const InstructionWalletTile({
    super.key,
    required this.address,
    required this.highlighted,
    required this.onSelected,
    this.supportingText,
    this.onOpenMenu,
    this.onRemove,
  });

  final AccountAddress address;
  final String? supportingText;
  final bool highlighted;
  final ValueChanged<AccountAddress> onSelected;
  final void Function(AccountAddress, Offset)? onOpenMenu;
  final ValueChanged<AccountAddress>? onRemove;

  @override
  Widget build(BuildContext context) {
    final remove = onRemove;
    final theme = Theme.of(context);
    final tile = ListTile(
      leading: AccountAddressAvatar(address: address, radius: 18),
      title: Text(
        address.toBase58(),
        maxLines: supportingText == null ? null : 1,
        overflow: supportingText == null ? null : TextOverflow.ellipsis,
      ),
      subtitle: switch (supportingText) {
        final text? => Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: highlighted
                ? theme.colorScheme.onSecondaryContainer
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
        null => null,
      },
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      selected: highlighted,
      selectedTileColor: theme.colorScheme.secondaryContainer,
      selectedColor: theme.colorScheme.onSecondaryContainer,
      onTap: () => onSelected(address),
    );
    if (remove == null) return tile;
    final label = AppLocalizations.of(context).instructionWalletRemove;
    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: label): () => remove(address),
      },
      child: GestureDetector(
        excludeFromSemantics: true,
        onSecondaryTapUp: (details) =>
            onOpenMenu?.call(address, details.globalPosition),
        onLongPressStart: (details) =>
            onOpenMenu?.call(address, details.globalPosition),
        child: tile,
      ),
    );
  }
}
