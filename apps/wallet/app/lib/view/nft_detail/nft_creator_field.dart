import 'package:application/nft.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';

class NftCreatorField extends StatelessWidget {
  const NftCreatorField(this.creator, {super.key});

  final NftCreator creator;

  static const _spacing = 8.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final supporting = [
      if (creator.share case final share?)
        DetailValueText.numbers(l10n.nftDetailCreatorShare(share.value)),
      if (creator.verified case final verified?)
        Text(
          verified
              ? l10n.nftDetailCreatorVerified
              : l10n.nftDetailCreatorUnverified,
        ),
    ];
    return TokenDetailField(
      label: l10n.nftDetailCreator,
      value: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _spacing,
        children: [
          AccountListTile(address: creator.address),
          if (supporting.isNotEmpty)
            DefaultTextStyle.merge(
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              child: Wrap(spacing: _spacing, children: supporting),
            ),
        ],
      ),
    );
  }
}
