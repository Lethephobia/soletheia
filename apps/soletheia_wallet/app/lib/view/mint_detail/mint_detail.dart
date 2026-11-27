import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'metadata_account_tile.dart';
import 'mint_detail_authority_field.dart';

class MintDetail extends ConsumerWidget {
  const MintDetail(this.mint, {super.key});

  static const _groupSpacing = 16.0;

  final MintAccount mint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final metadata = mint.metadata;
    final uri = metadata?.uri;
    final extra = uri == null
        ? null
        : ref.watch(tokenOffchainMetadataProvider(uri)).value;

    final overview = TokenDetailSection(
      children: [
        TokenDetailAddressField(
          label: l10n.tokenMintAddress,
          address: base58.encode(mint.address.value.bytes),
          copyTooltip: l10n.mintDetailCopyMintAddress,
          copiedMessage: l10n.mintDetailMintAddressCopied,
        ),
        TokenDetailField(
          label: l10n.mintDetailDecimals,
          value: Text(mint.decimals.value.toString()),
        ),
        TokenDetailField(
          label: l10n.mintDetailSupply,
          value: Text(mint.supply.toDecimalString(mint.decimals)),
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
          if (extra?.description case final description?
              when description.value.trim().isNotEmpty) ...[
            Text(description.value, style: theme.textTheme.bodyLarge),
            const SizedBox(height: _groupSpacing),
          ],
          overview,
          const SizedBox(height: _groupSpacing),
          Semantics(
            header: true,
            child: TokenFieldLabel(l10n.mintDetailTokenProgramHeading),
          ),
          TokenProgramTile(
            fallbackTitle: l10n.programDetailTitle,
            programId: mint.program.programId,
          ),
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
