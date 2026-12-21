import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../vanity_search.dart';

class VanitySearchTile extends ConsumerWidget {
  const VanitySearchTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(
      vanitySearchViewModelProvider.select((s) => s.backgroundSearch?.progress),
    );
    if (progress == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: const SizedBox.square(
          dimension: 24,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
        title: Text(l10n.walletAccountListVanitySearch),
        subtitle: Text(
          l10n.mnemonicWalletAccountCreationVanityProgress(
            progress.attempts,
            progress.elapsed.inSeconds,
          ),
        ),
        onTap: () => showDialog<void>(
          context: context,
          builder: (_) => const VanitySearchDialog(),
        ),
      ),
    );
  }
}
