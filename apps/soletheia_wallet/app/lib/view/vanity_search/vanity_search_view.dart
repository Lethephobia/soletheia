import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../button_group.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import 'vanity_search_estimate_view_model.dart';
import 'vanity_search_view_model.dart';

class VanitySearchView extends ConsumerWidget {
  const VanitySearchView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final search = ref.watch(
      vanitySearchViewModelProvider.select((state) => state.backgroundSearch),
    );
    if (search == null) {
      // The root navigator can still have an account form open above this pane.
      final route = GoRouterState.of(context);
      if (route.uri.path == route.matchedLocation) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) {
            return;
          }
          final router = GoRouter.of(context);
          if (router.state.uri.path == route.matchedLocation) {
            router.refresh();
          }
        });
      }
      return const DetailPanePlaceholder();
    }
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final pattern = search.pattern;
    final progress = search.progress;
    final estimate = formatVanitySearchEstimate(
      l10n,
      ref.watch(vanitySearchEstimateViewModelProvider(pattern)),
    );
    final fields = [
      if (pattern.prefix.isNotEmpty)
        (l10n.vanitySearchPrefix, pattern.prefix, null),
      if (pattern.suffix.isNotEmpty)
        (l10n.vanitySearchSuffix, pattern.suffix, null),
      (
        l10n.vanitySearchAttempts,
        formatDecimal(progress.attempts.toString(), l10n.localeName),
        estimate.attempts,
      ),
      (
        l10n.vanitySearchElapsed,
        l10n.vanitySearchSeconds(progress.elapsed.inSeconds),
        estimate.time,
      ),
    ];
    final breakpoint = PaneBreakpoint.of(context);
    final wide = breakpoint.isAtLeast(Bp.expanded);
    final colors = theme.colorScheme;
    return Material(
      color: colors.surface,
      borderRadius: wide ? BorderRadius.circular(16) : BorderRadius.zero,
      clipBehavior: wide ? Clip.antiAlias : Clip.none,
      child: SafeArea(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: colors.surface,
            scrolledUnderElevation: 0,
            title: Text(l10n.vanitySearchTitle),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(4),
              child: LinearProgressIndicator(
                semanticsLabel: l10n.walletAccountListVanitySearch,
              ),
            ),
          ),
          body: SingleChildScrollView(
            key: ValueKey(wide),
            primary: wide ? false : null,
            child: DetailPaneContent(
              padding: EdgeInsets.symmetric(
                horizontal: breakpoint == Bp.medium ? 24 : 16,
                vertical: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [
                  StandardButtonGroup(
                    actions: [
                      (
                        label: l10n.mnemonicWalletAccountCreationCancelSearch,
                        icon: Icons.close,
                        onPressed: search.canCancel
                            ? ref
                                  .read(vanitySearchViewModelProvider.notifier)
                                  .cancel
                            : null,
                      ),
                    ],
                  ),
                  for (final (label, value, supportingText) in fields)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(
                          label,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        Text(value, style: theme.textTheme.bodyLarge),
                        if (supportingText != null)
                          Text(
                            supportingText,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
