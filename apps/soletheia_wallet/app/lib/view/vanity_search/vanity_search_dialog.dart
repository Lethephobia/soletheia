import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'vanity_search_view_model.dart';

class VanitySearchDialog extends ConsumerWidget {
  const VanitySearchDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = vanitySearchViewModelProvider.select(
      (state) => state.backgroundSearch,
    );
    ref.listen(provider, (_, next) {
      if (next == null && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop();
      }
    });
    final search = ref.watch(provider);
    if (search == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final pattern = search.pattern;
    final progress = search.progress;
    final fields = [
      if (pattern.prefix.isNotEmpty) (l10n.vanitySearchPrefix, pattern.prefix),
      if (pattern.suffix.isNotEmpty) (l10n.vanitySearchSuffix, pattern.suffix),
      (
        l10n.vanitySearchAttempts,
        formatDecimal(progress.attempts.toString(), l10n.localeName),
      ),
      (
        l10n.vanitySearchElapsed,
        l10n.vanitySearchSeconds(progress.elapsed.inSeconds),
      ),
    ];
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.vanitySearchTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          const LinearProgressIndicator(),
          for (final (label, value) in fields)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(value, style: theme.textTheme.bodyLarge),
              ],
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: search.canCancel
              ? ref.read(vanitySearchViewModelProvider.notifier).cancel
              : null,
          child: Text(l10n.mnemonicWalletAccountCreationCancelSearch),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.vanitySearchClose),
        ),
      ],
    );
  }
}
