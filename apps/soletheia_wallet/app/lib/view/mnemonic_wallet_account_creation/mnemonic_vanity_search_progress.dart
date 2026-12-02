import 'package:application/vanity.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

class MnemonicVanitySearchProgress extends StatelessWidget {
  const MnemonicVanitySearchProgress({required this.progress, super.key});

  final VanitySearchProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      AppLocalizations.of(context).mnemonicWalletAccountCreationVanityProgress(
        progress.attempts,
        progress.elapsed.inSeconds,
      ),
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
