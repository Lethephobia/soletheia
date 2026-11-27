import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/token_list.dart';
import '../../token/sample_nft.dart';
import '../../token/sample_nft_artwork.dart';

class SampleNftTile extends StatelessWidget {
  const SampleNftTile({
    super.key,
    required this.sample,
    required this.selected,
  });

  final SampleNft sample;
  final bool selected;
  static const _labelPadding = EdgeInsets.all(8);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card.filled(
      margin: EdgeInsets.zero,
      color: selected ? theme.colorScheme.secondaryContainer : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => SampleNftDetailRoute(sample: sample).go(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: SampleNftArtwork(sample)),
            Padding(
              padding: _labelPadding,
              child: Text(
                AppLocalizations.of(context).tokenSampleNftName(sample.edition),
                style: theme.textTheme.titleSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
