import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'vanity_search_view_model.dart';
import 'vanity_search_view_state.dart';

class VanitySearchFeedback extends ConsumerWidget {
  const VanitySearchFeedback({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    ref.listen(vanitySearchViewModelProvider, (_, next) {
      final message = switch (next) {
        VanitySearchBackgroundSucceeded() => l10n.vanitySearchSuccess,
        VanitySearchBackgroundFailed() => l10n.vanitySearchFailure,
        _ => null,
      };
      if (message != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    });
    return child;
  }
}
