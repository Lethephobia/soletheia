import 'package:material_ui/material_ui.dart';

import '../l10n.dart';

/// Handles user-initiated dismissal of a form, including back and barrier taps.
class DiscardChangesScope extends StatelessWidget {
  const DiscardChangesScope({
    super.key,
    required this.hasChanges,
    required this.locked,
    required this.child,
  });

  final bool hasChanges;
  final bool locked;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: !locked && !hasChanges,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || locked || ModalRoute.of(context)?.isCurrent != true) {
          return;
        }
        final l10n = AppLocalizations.of(context);
        final discard = await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text(l10n.formDiscardTitle),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(l10n.formKeepEditing),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(l10n.formDiscardAction),
                ),
              ],
            );
          },
        );
        if (discard == true &&
            context.mounted &&
            ModalRoute.of(context)?.isCurrent == true) {
          Navigator.of(context).pop();
        }
      },
      child: child,
    );
  }
}
