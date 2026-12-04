import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';

class MetadataAccountDetail extends ConsumerWidget {
  const MetadataAccountDetail({super.key, required this.metadata, this.mint});

  final TokenMetadata metadata;
  final MintAccountAddress? mint;
  static const _groupSpacing = 16.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final uri = metadata.uri;
    final extra = uri == null
        ? null
        : switch (ref.watch(tokenOffchainMetadataProvider(uri))) {
            AsyncData(isLoading: false, :final value) => value,
            _ => null,
          };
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
              if (mint != null && metadata.name.value.isNotEmpty)
                TokenDetailField(
                  label: l10n.accountMetadataName,
                  value: Text(metadata.name.value),
                ),
              if (mint != null && metadata.symbol.value.isNotEmpty)
                TokenDetailField(
                  label: l10n.accountMetadataSymbol,
                  value: Text(metadata.symbol.value),
                ),
              if (mint case final mint?)
                TokenDetailField(
                  label: l10n.tokenAccountDetailMint,
                  value: AccountListTile(address: mint.value),
                ),
              if (uri != null)
                TokenMetadataUriField(uri, document: extra?.json),
              TokenAuthorityField(
                label: l10n.metadataAccountDetailUpdateAuthority,
                authority: metadata.updateAuthority,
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
