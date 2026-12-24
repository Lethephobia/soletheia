import 'dart:convert';

import 'package:application/nft.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';

class NftStandardSection extends StatelessWidget {
  const NftStandardSection(this.nft, {super.key});

  final Nft nft;

  static const _spacing = 16.0;
  static const _json = JsonEncoder.withIndent('  ');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return TokenDetailSection(
      spacing: _spacing,
      children: [
        if (nft.ownerProgram case final program?)
          TokenDetailField(
            label: l10n.nftOwnerProgram,
            value: AccountListTile(address: program),
          ),
        if (nft.mintAddress case final mint?)
          TokenDetailField(
            label: l10n.nftDetailMint,
            value: AccountListTile(address: mint.value),
          ),
        ...switch (nft.standard) {
          BubblegumNftStandard(:final tree, :final leafId) => [
            TokenDetailAddressField(
              label: l10n.nftMerkleTreeAddress,
              address: tree,
              copyTooltip: l10n.nftCopyMerkleTree,
              copiedMessage: l10n.nftMerkleTreeCopied,
            ),
            TokenDetailField(
              label: l10n.nftLeafId,
              value: DetailValueText(leafId.value.toString()),
            ),
          ],
          TokenMetadataNftStandard(:final supply) => [
            if (supply?.editionNumber case final edition?)
              TokenDetailField(
                label: l10n.nftDetailEditionNumber,
                value: DetailValueText(
                  formatDecimal(edition.value.toString(), l10n.localeName),
                ),
              ),
            if (supply?.masterEditionMint case final master?)
              TokenDetailField(
                label: l10n.nftDetailMasterEditionMint,
                value: AccountListTile(address: master.value),
              ),
            if (supply?.printCurrentSupply case final current?)
              TokenDetailField(
                label: l10n.nftDetailPrintSupply,
                value: DetailValueText(
                  formatDecimal(current.value.toString(), l10n.localeName),
                ),
              ),
            if (supply?.printMaxSupply case final maximum?)
              TokenDetailField(
                label: l10n.nftDetailMaxPrintSupply,
                value: DetailValueText(
                  formatDecimal(maximum.value.toString(), l10n.localeName),
                ),
              ),
          ],
          CoreNftStandard(
            :final mplCoreInfo,
            :final assetSigner,
            :final plugins,
          ) =>
            [
              if (mplCoreInfo?.numMinted case final minted?)
                TokenDetailField(
                  label: l10n.nftDetailCoreNumMinted,
                  value: DetailValueText(
                    formatDecimal(minted.value.toString(), l10n.localeName),
                  ),
                ),
              if (mplCoreInfo?.currentSize case final size?)
                TokenDetailField(
                  label: l10n.nftDetailCoreCurrentSize,
                  value: DetailValueText(
                    formatDecimal(size.value.toString(), l10n.localeName),
                  ),
                ),
              if (assetSigner != null)
                TokenDetailField(
                  label: l10n.nftDetailAssetSigner,
                  value: AccountListTile(address: assetSigner),
                ),
              if (plugins != null && plugins.value.isNotEmpty)
                TokenDetailField(
                  label: l10n.nftDetailCorePlugins,
                  value: DetailSelectionArea(
                    child: Text(
                      _json.convert(plugins.value),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ),
            ],
          Token2022NftStandard() => <Widget>[],
        },
      ],
    );
  }
}
