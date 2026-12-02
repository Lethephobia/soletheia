import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';
import 'metadata_account_detail_view_model.dart';

class MetadataAccountDetail extends ConsumerWidget {
  const MetadataAccountDetail({
    super.key,
    required this.mint,
    required this.metadataAddress,
  });

  final String mint;
  final String metadataAddress;
  static const _groupSpacing = 16.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final detail = ref.watch(
      metadataAccountDetailViewModelProvider(mint, metadataAddress),
    );
    if (detail == null) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: Text(l10n.tokenMetadataUnavailable)),
      );
    }
    final (:metadata, :extra) = detail;
    final uri = metadata.uri;
    final website = extra?.externalUrl ?? extra?.extensions?.website;
    return SliverPadding(
      padding: DetailPane.contentPaddingOf(
        context,
        const EdgeInsets.all(_groupSpacing),
      ),
      sliver: SliverList.list(
        children: [
          TokenDetailSection(
            children: [
              TokenDetailAddressField(
                label: l10n.metadataAccountDetailAddress,
                address: metadata.source.address,
                copyTooltip: l10n.metadataAccountDetailCopyAddress,
                copiedMessage: l10n.metadataAccountDetailAddressCopied,
              ),
              if (uri != null)
                TokenDetailField(
                  label: l10n.tokenMetadataUri,
                  value: MetadataUriLink(uri.value),
                ),
              TokenAuthorityField(
                label: l10n.metadataAccountDetailUpdateAuthority,
                authority: metadata.updateAuthority,
                copyTooltip: l10n.metadataAccountDetailCopyUpdateAuthority,
                copiedMessage: l10n.metadataAccountDetailUpdateAuthorityCopied,
              ),
              if (metadata.isMutable case final isMutable?)
                TokenDetailField(
                  label: l10n.metadataAccountDetailMutability,
                  value: Text(
                    isMutable
                        ? l10n.metadataAccountDetailMutable
                        : l10n.metadataAccountDetailImmutable,
                  ),
                ),
              if (website != null)
                TokenDetailField(
                  label: l10n.tokenWebsite,
                  value: MetadataUriLink(website.value),
                ),
              if (extra case final extra?)
                for (final attribute in extra.attributes)
                  TokenDetailField(
                    label: attribute.traitType.value,
                    value: Text(attribute.value.value),
                  ),
            ],
          ),
          const SizedBox(height: _groupSpacing),
          Semantics(
            header: true,
            child: TokenFieldLabel(l10n.metadataAccountDetailOwnerHeading),
          ),
          TokenProgramTile(
            fallbackTitle: l10n.metadataAccountDetailOwnerProgram,
            programId: metadata.source.owner.toBase58(),
          ),
        ],
      ),
    );
  }
}
