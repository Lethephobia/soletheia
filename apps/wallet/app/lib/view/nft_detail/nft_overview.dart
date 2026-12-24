import 'package:application/nft.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../nft.dart';
import '../../responsive.dart';
import '../../token.dart';

class NftOverview extends StatelessWidget {
  const NftOverview(this.nft, {super.key, required this.canSend});

  final Nft nft;
  final bool canSend;

  static const _corner = BorderRadius.all(Radius.circular(16));
  static const _spacing = 16.0;
  static const _columnSpacing = 24.0;
  static const _maxArtWidth = 400.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final artwork = AspectRatio(
      aspectRatio: 1,
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: _corner,
        clipBehavior: Clip.antiAlias,
        child: NftArtwork(nft, fit: BoxFit.contain),
      ),
    );
    final theme = Theme.of(context);
    final details = TokenDetailSection(
      spacing: _spacing,
      children: [
        if (canSend)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.tonalIcon(
              icon: const Icon(Icons.north_east),
              label: Text(l10n.tokenSend),
              onPressed: () {
                ScaffoldMessenger.of(context)
                  ..removeCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(l10n.tokenSendPreview(nftDisplayName(nft))),
                    ),
                  );
              },
            ),
          ),
        if (nft.description?.value case final text? when text.trim().isNotEmpty)
          DetailValueText(text),
        if (nft.collection case final collection?)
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
              Text(nftStandardLabel(l10n, nft.standard)),
              if (nft.standard case TokenMetadataNftStandard(
                tokenStandard: final kind?,
              ))
                Text(
                  _tokenStandard(l10n, kind),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        TokenDetailAddressField(
          label: l10n.nftAssetId,
          address: nft.id.value,
          copyTooltip: l10n.nftCopyAssetId,
          copiedMessage: l10n.nftAssetIdCopied,
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (Bp.fromConstraints(constraints).isAtLeast(Bp.medium)) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _columnSpacing,
            children: [
              Expanded(child: artwork),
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
                child: artwork,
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
