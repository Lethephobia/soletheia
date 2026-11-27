import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../token/sample_nft.dart';
import '../../token/sample_nft_artwork.dart';

class SampleNftDetailView extends StatelessWidget {
  const SampleNftDetailView({super.key, required this.sample});

  final SampleNft sample;
  static const _padding = EdgeInsets.all(16);
  static const _artSize = 384.0;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    final scaffold = Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        backgroundColor: surface,
        title: Text(
          AppLocalizations.of(context).tokenSampleNftName(sample.edition),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: _padding,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _artSize),
            child: AspectRatio(aspectRatio: 1, child: SampleNftArtwork(sample)),
          ),
        ),
      ),
    );
    if (!PaneBreakpoint.of(context).isAtLeast(Bp.expanded)) return scaffold;
    return Card.filled(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: scaffold,
    );
  }
}
