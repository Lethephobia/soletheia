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
              NftOverview(
                artwork: info.image == null
                    ? null
                    : NftAccountArtwork.preview(info.image),
                actions: const AccountActions(),
                description: metadata?.description,
                standard: l10n.nftStandardCore,
                address: TokenDetailAddressField(
                  label: l10n.nftAssetId,
                  address: asset.address.value,
                  copyTooltip: l10n.nftCopyAssetId,
                  copiedMessage: l10n.nftAssetIdCopied,
                ),
                lamports: asset.lamports,
                attributes: metadata?.attributes ?? const [],
              ),
              TokenDetailField(
                label: l10n.nftOwner,
                value: AccountListTile(address: asset.owner),
              ),
              MplCoreAssetFields(asset),
              TokenDetailField(
                label: l10n.nftOwnerProgram,
                value: AccountListTile(address: asset.ownerProgram),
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
