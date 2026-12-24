import 'package:application/nft.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../nft.dart';
import '../../routing/token_list.dart';

class NftTile extends ConsumerWidget {
  const NftTile({super.key, required this.nft, required this.selected});

  final Nft nft;
  final bool selected;

  static const _labelPadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 12,
  );
  static const _textSpacing = 4.0;
  static const _corner = Radius.circular(12);
  static const _selectedBorderWidth = 2.0;
  static const _artworkRatio = 1.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final name = nftDisplayName(nft);
    final assetId = nft.id.value.toBase58();
    final title = Text(
      name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.titleMedium?.copyWith(
        color: selected ? colors.onSecondaryContainer : colors.onSurface,
      ),
    );
    final collectionName = nft.collection?.name?.value.trim();
    final subtitle = collectionName != null && collectionName.isNotEmpty
        ? collectionName
        : ref.watch(
            nftSymbolViewModelProvider(symbol: nft.symbol, uri: nft.uri),
          );
    final caption = Padding(
      padding: _labelPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _textSpacing,
        children: [
          if (name == assetId)
            title
          else
            Tooltip(
              message: name,
              excludeFromSemantics: true,
              child: title,
            ),
          // Reserve one scaled line even when there is no supporting text.
          Text(
            subtitle == name ? '' : subtitle ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: selected
                  ? colors.onSecondaryContainer
                  : colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
    return Card(
      margin: EdgeInsets.zero,
      color: selected ? colors.secondaryContainer : null,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(_corner),
        side: selected
            ? BorderSide(color: colors.primary, width: _selectedBorderWidth)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          AspectRatio(
            aspectRatio: _artworkRatio,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: _corner),
              child: ColoredBox(
                color: colors.surfaceContainerLow,
                child: NftArtwork(nft),
              ),
            ),
          ),
          // Paint the ink response above the artwork and across the caption.
          Material(
            type: MaterialType.transparency,
            child: Semantics(
              selected: selected,
              button: true,
              child: InkWell(
                onTap: () {
                  NftDetailRoute(assetId: assetId).open(context);
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AspectRatio(aspectRatio: _artworkRatio),
                    caption,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
