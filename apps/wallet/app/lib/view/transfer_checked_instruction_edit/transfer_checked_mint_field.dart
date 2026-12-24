import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../nft.dart';
import '../../token/token_avatar.dart';
import '../../transaction/transfer_field_avatar.dart';
import 'transfer_checked_mint.dart';

class TransferCheckedMintField extends StatelessWidget {
  const TransferCheckedMintField({
    super.key,
    required this.choices,
    required this.selected,
    required this.selectedNftInfo,
    required this.onSelected,
  });

  final List<TransferCheckedMint> choices;
  final TransferCheckedMint? selected;
  final TokenDisplayInfo? selectedNftInfo;
  final ValueChanged<MintAccountAddress?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final firstNft = choices.indexWhere((item) => item.nft != null);

    DropdownMenuEntry<MintAccountAddress?> heading(String text) {
      return DropdownMenuEntry(
        value: null,
        enabled: false,
        label: '',
        // DropdownMenu adds 4dp before the label, but not before avatars.
        style: MenuItemButton.styleFrom(
          padding: const EdgeInsetsDirectional.only(start: 8, end: 12),
        ),
        labelWidget: Semantics(
          header: true,
          child: Text(
            text,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    String? label(TransferCheckedMint item) {
      final info = item.address == selected?.address
          ? selectedNftInfo ?? item.info
          : item.info;
      final name = info.name?.value.trim();
      final symbol = info.symbol?.value.trim();
      final values = item.nft == null ? [symbol, name] : [name, symbol];
      return values
          .whereType<String>()
          .where((text) => text.isNotEmpty)
          .firstOrNull;
    }

    Widget avatar(TransferCheckedMint item) {
      return switch (item.nft) {
        final nft? => SizedBox.square(
          dimension: TokenAvatar.radius * 2,
          child: NftAvatar(nft),
        ),
        null => TokenAvatar(item.info),
      };
    }

    DropdownMenuEntry<MintAccountAddress?> entry(TransferCheckedMint item) {
      final address = item.address.value.toBase58();
      final title = label(item);
      return DropdownMenuEntry(
        value: item.address,
        leadingIcon: avatar(item),
        label: title ?? address,
        labelWidget: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null)
              Text(
                title,
                style: theme.textTheme.bodyLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            Text(
              address,
              style: title == null
                  ? theme.textTheme.bodyLarge
                  : theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
            ),
          ],
        ),
      );
    }

    final current = selected;
    return DropdownMenuFormField<MintAccountAddress?>(
      key: ValueKey((
        current?.address,
        current == null ? null : label(current),
      )),
      initialSelection: current?.address,
      decorationBuilder: (context, controller) {
        return InputDecoration(
          prefixIcon: current == null
              ? null
              : TransferFieldAvatar(child: avatar(current)),
        );
      },
      onSelected: onSelected,
      selectOnly: true,
      expandedInsets: EdgeInsets.zero,
      label: Text(l10n.transferCheckedInstructionMint),
      helperText: l10n.transferCheckedInstructionRequired,
      dropdownMenuEntries: [
        if (firstNft > 0) heading(l10n.transferCheckedInstructionFungible),
        for (final (index, item) in choices.indexed) ...[
          if (firstNft > 0 && index == firstNft)
            heading(l10n.transferCheckedInstructionNonFungible),
          entry(item),
        ],
      ],
    );
  }
}
