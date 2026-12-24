import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../nft.dart';
import '../../responsive.dart';
import '../../token.dart';
import 'metadata_account_tile.dart';
import 'mint_detail_group.dart';
import 'mint_detail_view_model.dart';
import 'mint_extension_section.dart';
import 'mint_project_links.dart';
import 'mint_supply_field.dart';

class MintDetail extends ConsumerWidget {
  const MintDetail(
    this.mint, {
    super.key,
    this.titleName,
    this.artwork,
    required this.symbol,
  });

  static const _groupSpacing = 16.0;
  static const _sectionDivider = Divider(height: _groupSpacing * 2);

  final MintAccount mint;
  final TokenName? titleName;
  final TokenImageUri? artwork;
  final TokenSymbol? symbol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final source = mint.metadata?.source;
    final pointer = mint.extensionOf(MintExtensionType.metadataPointer);
    final pointerTarget = switch (pointer?.value) {
      MintExtensionMetadataPointer(:final metadataAddress) => metadataAddress,
      _ => null,
    };
    final sourceHeading = switch (source) {
      MetadataPointerSource()
          when pointer == null && !mint.hasTokenMetadataExtension =>
        l10n.mintExtensionMetadataPointerHeading,
      MetaplexSource(:final address) when address != pointerTarget =>
        l10n.tokenMetaplexPda,
      _ => null,
    };
    final state = ref.watch(mintDetailViewModelProvider(mint));
    final extra = state.offchain;
    final singleFieldSections = <Widget>[];
    final multiFieldSections = <Widget>[];
    for (final extension in mint.extensions) {
      final section = MintExtensionSection.fromExtension(
        extension,
        l10n: l10n,
        mint: mint,
        titleName: titleName,
        symbol: symbol,
      );
      if (section == null) continue;
      if (section.hasMultipleFields) {
        multiFieldSections.add(section);
      } else {
        singleFieldSections.add(section);
      }
    }
    final fields = [
      for (final entry in state.additionalMetadata.value.entries)
        TokenDetailField(label: entry.key, value: DetailValueText(entry.value)),
      if (!mint.isNonFungible)
        for (final attribute
            in extra?.attributes ?? const <TokenMetadataAttribute>[])
          TokenDetailField(
            label: attribute.traitType.value,
            value: DetailValueText(attribute.value.value),
          ),
      if (extra?.animationUrl case final animation?)
        TokenDetailField(
          label: l10n.mintDetailAnimation,
          value: MetadataUriLink(animation.value),
        ),
      if (extra?.properties?.category case final category?)
        TokenDetailField(
          label: l10n.mintDetailMediaCategory,
          value: DetailValueText(category.value),
        ),
      for (final file
          in extra?.properties?.files ?? const <TokenMetadataFile>[])
        TokenDetailField(
          label: file.type.value,
          value: MetadataUriLink(file.uri.value),
        ),
    ];
    final address = TokenDetailAddressField(
      label: l10n.tokenMintAddress,
      address: mint.address.value,
      copyTooltip: l10n.mintDetailCopyMintAddress,
      copiedMessage: l10n.mintDetailMintAddressCopied,
    );
    final image = artwork ?? extra?.image;
    final overview = TokenDetailSection(
      children: [
        if (!mint.isNonFungible) ...[
          address,
          SolBalanceField(lamports: mint.lamports),
        ],
        MintSupplyField(
          supply: mint.supply,
          decimals: mint.decimals,
          symbol: symbol,
        ),
        TokenAuthorityField(
          label: l10n.mintDetailMintAuthority,
          authority: mint.mintAuthority,
        ),
        TokenAuthorityField(
          label: l10n.mintDetailFreezeAuthority,
          authority: mint.freezeAuthority,
        ),
      ],
    );
    return DetailPaneContent.sliver(
      padding: const EdgeInsets.all(_groupSpacing),
      sliver: SliverList.list(
        children: [
          if (mint.isNonFungible) ...[
            NftOverview(
              artwork: image == null ? null : NftAccountArtwork.preview(image),
              actions: const AccountActions(),
              description: extra?.description,
              standard: mint.isMetaplexNft
                  ? l10n.nftStandardTokenMetadata
                  : l10n.nftStandardToken2022,
              address: address,
              lamports: mint.lamports,
              attributes: extra?.attributes ?? const [],
            ),
            const SizedBox(height: _groupSpacing),
          ] else ...[
            const AccountActions(),
            const SizedBox(height: _groupSpacing),
            if (extra?.description case final description?
                when description.value.trim().isNotEmpty) ...[
              DetailValueText(
                description.value,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: _groupSpacing),
            ],
          ],
          MintProjectLinks(mint: mint),
          overview,
          const SizedBox(height: _groupSpacing),
          MintDetailGroup(
            heading: l10n.tokenProgramHeading,
            child: TokenProgramTile(programId: mint.program.programId),
          ),
          for (final section in singleFieldSections) ...[
            const SizedBox(height: _groupSpacing),
            section,
          ],
          if (source != null && sourceHeading != null) ...[
            const SizedBox(height: _groupSpacing),
            MintDetailGroup(
              heading: sourceHeading,
              child: MetadataAccountTile(
                mint: mint.address,
                address: source.address,
              ),
            ),
          ],
          for (final section in multiFieldSections) ...[
            _sectionDivider,
            section,
          ],
          if (fields.isNotEmpty) ...[
            _sectionDivider,
            TokenDetailSection(children: fields),
          ],
        ],
      ),
    );
  }
}
