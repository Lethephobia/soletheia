import 'package:application/nft.dart';
import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../account.dart';
import '../l10n.dart';
import '../responsive.dart';
import '../token.dart';

class NftOverview extends StatelessWidget {
  const NftOverview({
    super.key,
    required this.artwork,
    required this.actions,
    required this.description,
    this.collection,
    required this.standard,
    this.tokenStandard,
    required this.address,
    required this.lamports,
    required this.attributes,
  });

  final Widget? artwork;
  final Widget? actions;
  final TokenDescription? description;
  final NftCollection? collection;
  final String standard;
  final TokenMetadataNftKind? tokenStandard;
  final TokenDetailAddressField address;
  final Lamports? lamports;
  final List<TokenMetadataAttribute> attributes;

  static const _spacing = 16.0;
  static const _columnSpacing = 24.0;
  static const _maxArtWidth = 400.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final details = TokenDetailSection(
      spacing: _spacing,
      children: [
        ?actions,
        if (description?.value case final text? when text.trim().isNotEmpty)
          DetailValueText(text),
        if (collection case final collection?)
          TokenDetailField(
            label: l10n.nftCollection,
            value: switch (collection.name?.value.trim()) {
              final name? when name.isNotEmpty => DetailValueText(name),
              _ => AccountListTile(address: collection.address),
            },
          ),
        TokenDetailField(
          label: l10n.nftStandard,
          value: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(standard),
              if (tokenStandard case final kind?)
                Text(
                  _tokenStandard(l10n, kind),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        address,
        if (lamports case final balance?) SolBalanceField(lamports: balance),
        if (attributes.isNotEmpty)
          Wrap(
            spacing: _columnSpacing,
            runSpacing: _spacing,
            children: [
              for (final attribute in attributes)
                TokenDetailField(
                  label: attribute.traitType.value,
                  value: DetailValueText(attribute.value.value),
                ),
            ],
          ),
      ],
    );
    final preview = artwork;
    if (preview == null) return details;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (Bp.fromConstraints(constraints).isAtLeast(Bp.medium)) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _columnSpacing,
            children: [
              Expanded(child: preview),
              Expanded(child: details),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _spacing,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxArtWidth),
                child: preview,
              ),
            ),
            details,
          ],
        );
      },
    );
  }

  String _tokenStandard(AppLocalizations l10n, TokenMetadataNftKind kind) {
    return switch (kind) {
      TokenMetadataNftKind.nonFungible => l10n.nftNonFungible,
      TokenMetadataNftKind.nonFungibleEdition => l10n.nftNonFungibleEdition,
      TokenMetadataNftKind.programmableNonFungible =>
        l10n.nftProgrammableNonFungible,
      TokenMetadataNftKind.programmableNonFungibleEdition =>
        l10n.nftProgrammableNonFungibleEdition,
    };
  }
}
