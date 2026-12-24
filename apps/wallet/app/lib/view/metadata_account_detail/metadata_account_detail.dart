import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';
import '../../token/token_metadata_view_model.dart';

class MetadataAccountDetail extends ConsumerWidget {
  const MetadataAccountDetail({super.key, required this.account});

  final TokenMetadataAccount account;
  static const _groupSpacing = 16.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final metadata = account.metadata;
    final uri = metadata.uri;
    final extra = uri == null
        ? null
        : ref.watch(
            tokenMetadataViewModelProvider(uri)
                .select((state) => state.metadata),
          );
    final website = extra?.externalUrl ?? extra?.extensions?.website;
    return DetailPaneContent.sliver(
      padding: const EdgeInsets.all(_groupSpacing),
      sliver: SliverList.list(
        children: [
          const AccountActions(),
          const SizedBox(height: _groupSpacing),
          TokenDetailSection(
            children: [
              TokenDetailAddressField(
                label: l10n.metadataAccountDetailAddress,
                address: metadata.source.address,
                copyTooltip: l10n.metadataAccountDetailCopyAddress,
                copiedMessage: l10n.metadataAccountDetailAddressCopied,
              ),
              SolBalanceField(lamports: account.lamports),
              if (metadata.name.value.isNotEmpty)
                TokenDetailField(
                  label: l10n.accountMetadataName,
                  value: DetailValueText(metadata.name.value),
                ),
              if (metadata.symbol.value.isNotEmpty)
                TokenDetailField(
                  label: l10n.accountMetadataSymbol,
                  value: DetailValueText(metadata.symbol.value),
                ),
              TokenDetailField(
                label: l10n.tokenAccountDetailMint,
                value: AccountListTile(address: account.mint.value),
              ),
              if (uri != null) TokenMetadataUriField(uri),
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
                    value: DetailValueText(attribute.value.value),
                  ),
            ],
          ),
          const SizedBox(height: _groupSpacing),
          Semantics(
            header: true,
            child: TokenFieldLabel(l10n.metadataAccountDetailOwnerProgram),
          ),
          TokenProgramTile(programId: metadata.source.owner.toBase58()),
        ],
      ),
    );
  }
}
