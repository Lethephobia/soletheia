import 'package:application/nft.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../token.dart';
import 'nft_image_uri.dart';

class NftArtwork extends ConsumerWidget {
  const NftArtwork(this.nft, {super.key});

  final Nft nft;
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
    final image = ref.watch(nftImageUriProvider(nft));
    if (image == null ||
        image.value.host.isEmpty ||
        !(image.value.isScheme('https') || image.value.isScheme('http'))) {
      return placeholder;
    }
    final provider = ref.watch(tokenImageProvider(image)).asData?.value;
    if (provider == null) return placeholder;
    return Image(
      image: provider,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
