import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../nft.dart';
import '../../token.dart';

class MintDetailTitle extends StatelessWidget {
  const MintDetailTitle({super.key, required this.mint, required this.info});

  static const _spacing = 12.0;
  static const _subtitleSpacing = 4.0;

  final MintAccount mint;
  final TokenDisplayInfo info;

  @override
  Widget build(BuildContext context) {
    final displayName = tokenDisplayName(mint.address, info);
    final name = Text(
      displayName,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final settings = context
        .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
    if (settings == null || settings.currentExtent <= settings.minExtent) {
      return name;
    }
    final symbol = info.symbol?.value.trim();
    final theme = Theme.of(context);
    return Row(
      spacing: _spacing,
      children: [
        ExcludeSemantics(
          child: mint.isNonFungible
              ? NftAccountArtwork.thumbnail(info.image)
              : TokenAvatar(info),
        ),
        Flexible(
          child: Column(
            spacing: _subtitleSpacing,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              name,
              if (symbol != null && symbol.isNotEmpty)
                Text(
                  symbol,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
