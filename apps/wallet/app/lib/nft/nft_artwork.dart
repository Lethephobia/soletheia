import 'package:application/nft.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'nft_artwork_view_model.dart';

class NftArtwork extends ConsumerWidget {
  const NftArtwork(this.nft, {super.key, this.fit = BoxFit.cover});

  final Nft nft;
  final BoxFit fit;
  static const _iconSize = 48.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.surfaceContainerLow,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          color: colors.onSurfaceVariant,
          size: _iconSize,
        ),
      ),
    );
    final provider = ref.watch(nftArtworkViewModelProvider(nft));
    if (provider == null) return placeholder;
    return Image(
      image: provider,
      fit: fit,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
