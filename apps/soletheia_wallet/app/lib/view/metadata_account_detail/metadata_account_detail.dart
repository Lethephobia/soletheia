import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'metadata_uri_link.dart';

class MetadataAccountDetail extends ConsumerWidget {
  const MetadataAccountDetail({super.key, required this.metadata});

  final TokenMetadata metadata;
  static const _groupSpacing = 16.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final uri = metadata.uri;
    final extra = uri == null
        ? null
        : ref.watch(tokenOffchainMetadataProvider(uri)).value;
    return SliverPadding(
      padding: const EdgeInsets.all(_groupSpacing),
      sliver: SliverList.list(
        children: [
          TokenDetailSection(
            children: [
              TokenDetailAddressField(
                label: l10n.metadataAccountDetailAddress,
                address: base58.encode(metadata.source.address.bytes),
                copyTooltip: l10n.metadataAccountDetailCopyAddress,
                copiedMessage: l10n.metadataAccountDetailAddressCopied,
              ),
              if (uri != null)
                TokenDetailField(
                  label: l10n.tokenMetadataUri,
                  value: MetadataUriLink(uri.value),
                ),
              if (extra?.externalUrl case final website?)
                TokenDetailField(
                  label: l10n.tokenWebsite,
                  value: MetadataUriLink(website.value),
                ),
              if (extra != null)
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
            programId: base58.encode(metadata.source.ownerProgramId.bytes),
          ),
        ],
      ),
    );
  }
}
