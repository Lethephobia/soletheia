import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'mint_detail_address_field.dart';
import 'mint_detail_authority_field.dart';
import 'mint_detail_field.dart';
import 'mint_detail_section.dart';
import 'mint_program_tile.dart';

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

    final overview = MintDetailSection(
      children: [
        MintDetailAddressField(
          label: l10n.tokenMintAddress,
          address: base58.encode(mint.address.value.bytes),
          copyTooltip: l10n.mintDetailCopyMintAddress,
          copiedMessage: l10n.mintDetailMintAddressCopied,
        ),
        MintDetailField(
          label: l10n.mintDetailDecimals,
          value: Text(mint.decimals.value.toString()),
        ),
        MintDetailField(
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
    final metadataDetails = metadata == null
        ? Text(
            l10n.tokenMetadataUnavailable,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        : MintDetailSection(
            children: [
              Semantics(
                header: true,
                child: Text(switch (metadata.source) {
                  MetadataPointerSource() => l10n.tokenMetadataPointer,
                  MetaplexSource() => l10n.tokenMetaplexPda,
                }, style: theme.textTheme.titleSmall),
              ),
              MintDetailAddressField(
                label: l10n.tokenMetadataAccount,
                address: base58.encode(metadata.source.address.bytes),
                copyTooltip: l10n.mintDetailCopyMetadataAddress,
                copiedMessage: l10n.mintDetailMetadataAddressCopied,
              ),
              if (uri != null)
                MintDetailField(
                  label: l10n.tokenMetadataUri,
                  value: Text(uri.value.toString()),
                ),
              if (extra?.externalUrl case final website?)
                MintDetailField(
                  label: l10n.tokenWebsite,
                  value: Text(website.value.toString()),
                ),
              if (extra != null)
                for (final attribute in extra.attributes)
                  MintDetailField(
                    label: attribute.traitType.value,
                    value: Text(attribute.value.value),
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
          MintProgramTile(
            fallbackTitle: l10n.programDetailTitle,
            programId: mint.program.programId,
          ),
          const SizedBox(height: _groupSpacing),
          metadataDetails,
          if (metadata != null) ...[
            const SizedBox(height: _groupSpacing),
            MintProgramTile(
              fallbackTitle: l10n.mintDetailMetadataOwnerProgram,
              programId: base58.encode(metadata.source.ownerProgramId.bytes),
            ),
          ],
        ],
      ),
    );
  }
}
