import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../nft.dart';
import '../../responsive.dart';
import '../../token.dart';
import 'nft_actions.dart';
import 'nft_creator_field.dart';
import 'nft_ownership_section.dart';
import 'nft_standard_section.dart';

class NftDetail extends StatelessWidget {
  const NftDetail(
    this.nft, {
    super.key,
    required this.account,
    required this.canSend,
  });

  final Nft nft;
  final AccountPayload? account;
  final bool canSend;

  static const _spacing = 16.0;
  static const _corner = BorderRadius.all(Radius.circular(16));
  static const _basisPointsPerUnit = 10000;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final royalty = nft.royalty;
    final creators = switch (nft.standard) {
      BubblegumNftStandard(:final creatorsRaw?) when nft.creators.isEmpty =>
        creatorsRaw,
      _ => nft.creators,
    };
    return TokenDetailSection(
      spacing: _spacing,
      children: [
        NftOverview(
          artwork: AspectRatio(
            aspectRatio: 1,
            child: Material(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: _corner,
              clipBehavior: Clip.antiAlias,
              child: NftArtwork(nft, fit: BoxFit.contain),
            ),
          ),
          actions: nft.standard is BubblegumNftStandard
              ? null
              : NftActions(assetId: nft.id, canSend: canSend),
          description: nft.description,
          collection: nft.collection,
          standard: nftStandardLabel(l10n, nft.standard),
          tokenStandard: switch (nft.standard) {
            TokenMetadataNftStandard(:final tokenStandard) => tokenStandard,
            _ => null,
          },
          address: TokenDetailAddressField(
            label: l10n.nftAssetId,
            address: nft.id.value,
            copyTooltip: l10n.nftCopyAssetId,
            copiedMessage: l10n.nftAssetIdCopied,
          ),
          lamports: account?.lamports,
          attributes: nft.attributes,
        ),
        NftOwnershipSection(nft),
        if (account case final MplCoreAssetAccount asset)
          MplCoreAssetFields(asset),
        NftStandardSection(
          nft,
          ownerProgram: account?.ownerProgram ?? nft.ownerProgram,
        ),
        for (final creator in creators) NftCreatorField(creator),
        if (_royaltyRate(royalty, l10n.localeName) case final rate?)
          TokenDetailField(
            label: l10n.nftDetailRoyalty,
            value: DetailValueText.numbers(rate),
          ),
        if (royalty?.target case final recipient?)
          TokenDetailField(
            label: l10n.nftDetailRoyaltyTarget,
            value: AccountListTile(address: recipient),
          ),
        if (nft.externalUrl case final website?)
          TokenDetailField(
            label: l10n.tokenWebsite,
            value: MetadataUriLink(website.value),
          ),
        if (nft.uri case final uri?) TokenMetadataUriField(uri),
      ],
    );
  }

  String? _royaltyRate(NftRoyalty? royalty, String locale) {
    final rate = switch (royalty) {
      NftRoyalty(basisPoints: final bps?) => bps.value / _basisPointsPerUnit,
      NftRoyalty(percent: final percent?) => percent.value,
      _ => null,
    };
    if (rate == null) return null;
    final format = NumberFormat.percentPattern(locale)
      ..maximumFractionDigits = 2;
    return format.format(rate);
  }
}
