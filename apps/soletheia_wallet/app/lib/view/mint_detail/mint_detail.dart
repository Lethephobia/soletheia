import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'metadata_account_tile.dart';
import 'mint_detail_authority_field.dart';
import 'mint_extension_tile.dart';
import 'mint_supply_field.dart';

class MintDetail extends StatelessWidget {
  const MintDetail(
    this.mint, {
    super.key,
    required this.symbol,
    this.description,
  });

  static const _groupSpacing = 16.0;

  final String? description;
  final MintAccount mint;
  final TokenSymbol? symbol;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final metadata = mint.metadata;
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
        MintDetailAuthorityField(
          label: l10n.mintDetailMintAuthority,
          authority: mint.mintAuthority,
          copyTooltip: l10n.mintDetailCopyMintAuthority,
          copiedMessage: l10n.mintDetailMintAuthorityCopied,
        ),
        MintDetailAuthorityField(
          label: l10n.mintDetailFreezeAuthority,
          authority: mint.freezeAuthority,
          copyTooltip: l10n.mintDetailCopyFreezeAuthority,
          copiedMessage: l10n.mintDetailFreezeAuthorityCopied,
        ),
      ],
    );
    return SliverPadding(
      padding: const EdgeInsets.all(_groupSpacing),
      sliver: SliverList.list(
        children: [
          if (description case final description?) ...[
            Text(description, style: theme.textTheme.bodyLarge),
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
          if (metadata == null)
            Text(
              l10n.mintDetailMetadataUnavailable,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else
            MetadataAccountTile(mint: mint.address, source: metadata.source),
        ],
      ),
    );
  }
}
