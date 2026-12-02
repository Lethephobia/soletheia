import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';
import 'metadata_account_tile.dart';
import 'mint_detail_view_model.dart';
import 'mint_extension_tile.dart';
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
    final metadata = mint.metadata;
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
          Semantics(
            header: true,
            child: TokenFieldLabel(l10n.tokenProgramHeading),
          ),
          TokenProgramTile(
            fallbackTitle: l10n.programDetailTitle,
            programId: mint.program.programId,
          ),
          if (mint.program == TokenProgram.token2022) ...[
            const SizedBox(height: _groupSpacing),
            Semantics(
              header: true,
              child: TokenFieldLabel(l10n.mintDetailExtensionsHeading),
            ),
            if (mint.extensions.isEmpty)
              Text(
                l10n.mintDetailNoExtensions,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else
              for (final extension in mint.extensions)
                MintExtensionTile(extension: extension, mint: mint.address),
          ],
          const SizedBox(height: _groupSpacing),
          Semantics(
            header: true,
            child: TokenFieldLabel(l10n.mintDetailMetadataHeading),
          ),
          if (metadata == null && fields.isEmpty)
            Text(
              l10n.mintDetailMetadataUnavailable,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          if (metadata != null)
            MetadataAccountTile(mint: mint.address, source: metadata.source),
          for (final field in fields)
            Padding(
              padding: const EdgeInsets.only(top: _groupSpacing),
              child: field,
            ),
        ],
      ),
    );
  }
}
