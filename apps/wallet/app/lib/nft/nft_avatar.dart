import 'package:application/nft.dart';
import 'package:material_ui/material_ui.dart';

import 'nft_artwork.dart';

class NftAvatar extends StatelessWidget {
  const NftAvatar(this.nft, {super.key});

  final Nft? nft;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox.square(
        dimension: 40,
        child: switch (nft) {
          final asset? => NftArtwork(asset),
          null => const Icon(Icons.image_outlined),
        },
      ),
    );
  }
}
