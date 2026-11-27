import 'package:material_ui/material_ui.dart';

import '../../responsive.dart';
import '../../token/sample_nft.dart';
import 'sample_nft_tile.dart';

class NonFungibleTokenGrid extends StatelessWidget {
  const NonFungibleTokenGrid({super.key, this.selected});

  final SampleNft? selected;
  static const _spacing = 8.0;
  static const _maxTileWidth = 220.0;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsets.only(bottom: Bp.of(context) == Bp.compact ? 80 : 16),
      sliver: SliverGrid.extent(
        maxCrossAxisExtent: _maxTileWidth,
        mainAxisSpacing: _spacing,
        crossAxisSpacing: _spacing,
        children: [
          for (final sample in SampleNft.values)
            SampleNftTile(sample: sample, selected: sample == selected),
        ],
      ),
    );
  }
}
