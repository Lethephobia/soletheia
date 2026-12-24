import 'package:application/nft.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';
import 'nft_creator_field.dart';
import 'nft_overview.dart';
import 'nft_ownership_section.dart';
import 'nft_standard_section.dart';

class NftDetail extends StatelessWidget {
  const NftDetail(this.nft, {super.key, required this.canSend});

  final Nft nft;
  final bool canSend;

  static const _spacing = 16.0;
  static const _traitSpacing = 24.0;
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
        NftOverview(nft, canSend: canSend),
        NftOwnershipSection(nft),
        NftStandardSection(nft),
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
        if (nft.attributes.isNotEmpty)
          Wrap(
            spacing: _traitSpacing,
            runSpacing: _spacing,
            children: [
              for (final attribute in nft.attributes)
                TokenDetailField(
                  label: attribute.traitType.value,
                  value: DetailValueText(attribute.value.value),
                ),
            ],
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
