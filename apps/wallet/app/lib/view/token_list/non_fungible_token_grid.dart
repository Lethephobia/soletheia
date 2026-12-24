import 'package:application/nft.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../shell/account_tokens.dart';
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
      padding: EdgeInsets.only(
        bottom:
            Bp.of(context) == Bp.compact &&
                AccountTokensShell.addressOf(context) == null
            ? 80
            : 16,
      ),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          // Let each row size its captions with the user's text scale.
          final columns =
              ((constraints.crossAxisExtent + _spacing) /
                      (_maxTileWidth + _spacing))
                  .ceil();
          return SliverList.separated(
            itemCount: (nfts.length / columns).ceil(),
            separatorBuilder: (_, _) => const SizedBox(height: _spacing),
            itemBuilder: (context, row) {
              final start = row * columns;
              return Row(
                spacing: _spacing,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = start; i < start + columns; i++)
                    Expanded(
                      child: i < nfts.length
                          ? NftTile(
                              key: ValueKey(nfts[i].id),
                              nft: nfts[i],
                              selected:
                                  selectedAssetId ==
                                  nfts[i].id.value.toBase58(),
                            )
                          : const SizedBox.shrink(),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
