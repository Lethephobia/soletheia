import 'package:application/account.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';

class TransferSolDestinationTile extends StatelessWidget {
  const TransferSolDestinationTile({
    super.key,
    required this.address,
    required this.highlighted,
    required this.onSelected,
    this.onOpenMenu,
    this.onRemove,
  });

  final AccountAddress address;
  final bool highlighted;
  final ValueChanged<AccountAddress> onSelected;
  final void Function(AccountAddress, Offset)? onOpenMenu;
  final ValueChanged<AccountAddress>? onRemove;

  @override
  Widget build(BuildContext context) {
    final remove = onRemove;
    final tile = ListTile(
      leading: remove == null
          ? AccountAddressAvatar(address: address)
          : const SizedBox.square(dimension: 32, child: Icon(Icons.history)),
      title: Text(address.toBase58()),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      selected: highlighted,
      selectedTileColor: Theme.of(context).colorScheme.secondaryContainer,
      selectedColor: Theme.of(context).colorScheme.onSecondaryContainer,
      onTap: () => onSelected(address),
    );
    if (remove == null) return tile;
    final label = AppLocalizations.of(context).transferSolDestinationRemove;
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
