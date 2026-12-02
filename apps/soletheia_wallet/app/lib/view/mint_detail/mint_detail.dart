import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';
import 'metadata_account_tile.dart';
import 'mint_detail_group.dart';
import 'mint_detail_view_model.dart';
import 'mint_extension_section.dart';
import 'mint_project_links.dart';
import 'mint_supply_field.dart';

class MintDetail extends ConsumerWidget {
  const MintDetail(this.mint, {super.key, required this.symbol});

  static const _groupSpacing = 16.0;

  final MintAccount mint;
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
      MetadataPointerSource() when pointer == null =>
        l10n.mintExtensionMetadataPointerHeading,
      MetaplexSource(:final address) when address != pointerTarget =>
        l10n.tokenMetaplexPda,
      _ => null,
    };
    final mintAddress = mint.address.value.toBase58();
    final state = ref.watch(mintDetailViewModelProvider(mintAddress));
    final extra = state.offchain;
    final fields = [
      if (extra?.externalUrl != null || extra?.extensions != null)
        MintProjectLinks(mint: mintAddress),
      for (final entry in state.additionalMetadata.value.entries)
        TokenDetailField(label: entry.key, value: Text(entry.value)),
      for (final attribute
          in extra?.attributes ?? const <TokenMetadataAttribute>[])
        TokenDetailField(
          label: attribute.traitType.value,
          value: Text(attribute.value.value),
        ),
      if (extra?.animationUrl case final animation?)
        TokenDetailField(
          label: l10n.mintDetailAnimation,
          value: MetadataUriLink(animation.value),
        ),
      if (extra?.properties?.category case final category?)
        TokenDetailField(
          label: l10n.mintDetailMediaCategory,
          value: Text(category.value),
        ),
      for (final file
          in extra?.properties?.files ?? const <TokenMetadataFile>[])
        TokenDetailField(
          label: file.type.value,
          value: MetadataUriLink(file.uri.value),
        ),
    ];
    final overview = TokenDetailSection(
      children: [
        TokenDetailAddressField(
          label: l10n.tokenMintAddress,
          address: mint.address.value,
          copyTooltip: l10n.mintDetailCopyMintAddress,
          copiedMessage: l10n.mintDetailMintAddressCopied,
        ),
        MintSupplyField(
          supply: mint.supply,
          decimals: mint.decimals,
          symbol: symbol,
        ),
        TokenAuthorityField(
          label: l10n.mintDetailMintAuthority,
          authority: mint.mintAuthority,
          copyTooltip: l10n.mintDetailCopyMintAuthority,
          copiedMessage: l10n.mintDetailMintAuthorityCopied,
        ),
        TokenAuthorityField(
          label: l10n.mintDetailFreezeAuthority,
          authority: mint.freezeAuthority,
          copyTooltip: l10n.mintDetailCopyFreezeAuthority,
          copiedMessage: l10n.mintDetailFreezeAuthorityCopied,
        ),
      ],
    );
    return SliverPadding(
      padding: DetailPane.contentPaddingOf(
        context,
        const EdgeInsets.all(_groupSpacing),
      ),
      sliver: SliverList.list(
        children: [
          if (extra?.description case final description?
              when description.value.trim().isNotEmpty) ...[
            Text(description.value, style: theme.textTheme.bodyLarge),
            const SizedBox(height: _groupSpacing),
          ],
          overview,
          const SizedBox(height: _groupSpacing),
          MintDetailGroup(
            heading: l10n.tokenProgramHeading,
            child: TokenProgramTile(
              fallbackTitle: l10n.programDetailTitle,
              programId: mint.program.programId,
            ),
          ),
          for (final extension in mint.extensions) ...[
            const SizedBox(height: _groupSpacing),
            MintExtensionSection(extension: extension, mint: mint),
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
          if (fields.isNotEmpty) ...[
            const SizedBox(height: _groupSpacing),
            MintDetailGroup(
              heading: l10n.mintDetailProjectMetadataHeading,
              child: TokenDetailSection(children: fields),
            ),
          ] else if (source == null &&
              pointer == null &&
              !mint.hasTokenMetadataExtension) ...[
            const SizedBox(height: _groupSpacing),
            MintDetailGroup(
              heading: l10n.mintDetailMetadataHeading,
              child: Text(
                l10n.mintDetailMetadataUnavailable,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
