import 'package:application/nft.dart';
import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../nft.dart';
import '../../responsive.dart';
import '../../token.dart';
import '../../token/token_metadata_view_model.dart';

class MplCoreAssetDetailView extends ConsumerWidget {
  const MplCoreAssetDetailView({
    super.key,
    required this.asset,
    required this.info,
    this.leading,
    this.progress,
  });

  final MplCoreAssetAccount asset;
  final TokenDisplayInfo info;
  final Widget? leading;
  final Widget? progress;

  static const _spacing = 16.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final title =
        info.name?.value ?? info.symbol?.value ?? l10n.accountKindMplCoreAsset;
    final symbol = info.symbol?.value;
    final uri = asset.uri;
    final metadata = uri == null
        ? null
        : ref.watch(tokenMetadataViewModelProvider(uri)).metadata;
    final website = metadata?.externalUrl ?? metadata?.extensions?.website;
    return TokenDetailScaffold(
      address: asset.address.value.toBase58(),
      title: title,
      subtitle: symbol == title ? null : symbol,
      leading: leading,
      progress: progress,
      body: DetailPaneContent.sliver(
        padding: const EdgeInsets.all(_spacing),
        sliver: SliverToBoxAdapter(
          child: TokenDetailSection(
            spacing: _spacing,
            children: [
              const AccountActions(),
              if (info.image case final image?)
                NftAccountArtwork.preview(image),
              if (metadata?.description?.value case final text?
                  when text.trim().isNotEmpty)
                DetailValueText(text),
              TokenDetailField(
                label: l10n.nftStandard,
                value: Text(l10n.nftStandardCore),
              ),
              TokenDetailAddressField(
                label: l10n.nftAssetId,
                address: asset.address.value,
                copyTooltip: l10n.nftCopyAssetId,
                copiedMessage: l10n.nftAssetIdCopied,
              ),
              SolBalanceField(lamports: asset.lamports),
              TokenDetailField(
                label: l10n.nftOwner,
                value: AccountListTile(address: asset.owner),
              ),
              switch (asset.updateAuthority) {
                MplCoreUpdateAuthorityCollection(:final value) =>
                  TokenDetailField(
                    label: l10n.mplCoreAssetCollectionAuthority,
                    value: AccountListTile(address: value),
                  ),
                MplCoreUpdateAuthorityAddress(:final value) =>
                  TokenAuthorityField(
                    label: l10n.mplCoreAssetUpdateAuthority,
                    authority: value,
                  ),
                MplCoreUpdateAuthorityNone() => TokenAuthorityField(
                  label: l10n.mplCoreAssetUpdateAuthority,
                  authority: null,
                ),
              },
              if (asset.seq case final seq?)
                TokenDetailField(
                  label: l10n.mplCoreAssetSequence,
                  value: DetailValueText(
                    formatDecimal(seq.value.toString(), l10n.localeName),
                  ),
                ),
              TokenDetailField(
                label: l10n.accountDetailSpace,
                value: DetailValueText.numbers(
                  l10n.accountDataBytes(asset.data.space),
                ),
              ),
              TokenDetailField(
                label: l10n.nftOwnerProgram,
                value: AccountListTile(address: asset.ownerProgram),
              ),
              if (metadata != null)
                for (final attribute in metadata.attributes)
                  TokenDetailField(
                    label: attribute.traitType.value,
                    value: DetailValueText(attribute.value.value),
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
      ),
    );
  }
}
