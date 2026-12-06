import 'package:application/nft.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';
import '../../token/token_metadata_view_model.dart';
import 'nft_overview.dart';

class NftDetail extends ConsumerWidget {
  const NftDetail(this.nft, {super.key});

  final Nft nft;
  static const _spacing = 16.0;
  static const _traitSpacing = 24.0;
  static const _fabClearance = 80.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final uri = nft.uri;
    final metadata = uri == null
        ? null
        : ref.watch(
            tokenMetadataViewModelProvider(uri)
                .select((state) => state.metadata),
          );
    final website =
        nft.externalUrl ??
        metadata?.externalUrl ??
        metadata?.extensions?.website;
    final attributes = metadata != null && metadata.attributes.isNotEmpty
        ? metadata.attributes
        : nft.attributes;
    return SliverPadding(
      padding: DetailPane.contentPaddingOf(
        context,
        EdgeInsets.fromLTRB(
          _spacing,
          _spacing,
          _spacing,
          Bp.of(context) == Bp.compact ? _fabClearance : _spacing,
        ),
      ),
      sliver: SliverToBoxAdapter(
        child: TokenDetailSection(
          spacing: _spacing,
          children: [
            NftOverview(nft),
            TokenDetailField(
              label: l10n.nftOwner,
              value: AccountListTile(address: nft.owner),
            ),
            if (nft.ownerProgram case final program?)
              TokenDetailField(
                label: l10n.nftOwnerProgram,
                value: AccountListTile(address: program),
              ),
            if (nft.standard case BubblegumNftStandard(
              :final tree,
              :final leafId,
            )) ...[
              TokenDetailAddressField(
                label: l10n.nftMerkleTree,
                address: tree,
                copyTooltip: l10n.nftCopyMerkleTree,
                copiedMessage: l10n.nftMerkleTreeCopied,
              ),
              TokenDetailField(
                label: l10n.nftLeafId,
                value: Text(leafId.value.toString()),
              ),
            ],
            if (attributes.isNotEmpty)
              Wrap(
                spacing: _traitSpacing,
                runSpacing: _spacing,
                children: [
                  for (final attribute in attributes)
                    TokenDetailField(
                      label: attribute.traitType.value,
                      value: Text(attribute.value.value),
                    ),
                ],
              ),
            if (website != null)
              TokenDetailField(
                label: l10n.tokenWebsite,
                value: MetadataUriLink(website.value),
              ),
            if (uri != null) TokenMetadataUriField(uri),
          ],
        ),
      ),
    );
  }
}
