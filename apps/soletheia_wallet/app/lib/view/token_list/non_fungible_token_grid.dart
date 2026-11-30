import 'package:application/nft.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import 'nft_tile.dart';

class NonFungibleTokenGrid extends StatelessWidget {
  const NonFungibleTokenGrid({
    super.key,
    required this.nfts,
    this.selectedAssetId,
  });

  final List<Nft> nfts;
  final String? selectedAssetId;
  static const _spacing = 8.0;
  static const _maxTileWidth = 220.0;
  static const _emptyPadding = EdgeInsets.symmetric(vertical: 16);

  @override
  Widget build(BuildContext context) {
    if (nfts.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: _emptyPadding,
          child: Text(
            AppLocalizations.of(context).nftListEmpty,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }
    return SliverPadding(
      padding: EdgeInsets.only(bottom: Bp.of(context) == Bp.compact ? 80 : 16),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: _maxTileWidth,
          mainAxisSpacing: _spacing,
          crossAxisSpacing: _spacing,
        ),
        itemCount: nfts.length,
        itemBuilder: (context, index) {
          final nft = nfts[index];
          return NftTile(
            key: ValueKey(nft.id),
            nft: nft,
            selected: selectedAssetId == nft.id.value.toBase58(),
          );
        },
      ),
    );
  }
}
