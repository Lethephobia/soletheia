import 'package:application/nft.dart';
import 'package:material_ui/material_ui.dart';

import '../../nft.dart';
import '../../routing/token_list.dart';

class NftTile extends StatelessWidget {
  const NftTile({super.key, required this.nft, required this.selected});

  final Nft nft;
  final bool selected;
  static const _labelPadding = EdgeInsets.all(8);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card.filled(
      margin: EdgeInsets.zero,
      color: selected ? theme.colorScheme.secondaryContainer : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          NftDetailRoute(assetId: nft.id.value.toBase58()).go(context);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: NftArtwork(nft.imageUri)),
            Padding(
              padding: _labelPadding,
              child: Text(
                nftDisplayName(nft),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
