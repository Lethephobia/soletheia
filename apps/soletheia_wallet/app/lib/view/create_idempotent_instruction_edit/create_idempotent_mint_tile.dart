import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../token/token_avatar.dart';
import '../../transaction/instruction_mint.dart';

class CreateIdempotentMintTile extends StatelessWidget {
  const CreateIdempotentMintTile({
    super.key,
    required this.item,
    required this.highlighted,
    required this.onSelected,
  });

  final InstructionMint item;
  final bool highlighted;
  final ValueChanged<MintAccountAddress> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = item.info.symbol?.value ?? item.info.name?.value;
    final address = Text(
      item.mint.address.value.toBase58(),
      style: theme.textTheme.bodySmall,
    );
    return ListTile(
      leading: TokenAvatar(item.info),
      title: label == null
          ? address
          : Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: label == null ? null : address,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      selected: highlighted,
      selectedTileColor: theme.colorScheme.secondaryContainer,
      selectedColor: theme.colorScheme.onSecondaryContainer,
      onTap: () => onSelected(item.mint.address),
    );
  }
}
