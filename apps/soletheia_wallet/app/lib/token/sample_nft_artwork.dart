import 'package:material_ui/material_ui.dart';

import 'sample_nft.dart';

class SampleNftArtwork extends StatelessWidget {
  const SampleNftArtwork(this.sample, {super.key});

  final SampleNft sample;
  static const _iconSize = 56.0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (background, foreground) = switch (sample) {
      SampleNft.orbit => (colors.primaryContainer, colors.onPrimaryContainer),
      SampleNft.night => (colors.inverseSurface, colors.onInverseSurface),
      SampleNft.sun => (colors.tertiaryContainer, colors.onTertiaryContainer),
      SampleNft.mountain => (
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
    };
    return ColoredBox(
      color: background,
      child: Center(
        child: Icon(sample.icon, color: foreground, size: _iconSize),
      ),
    );
  }
}
