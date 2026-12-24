import 'package:material_ui/material_ui.dart';

import '../../form.dart';
import '../../l10n.dart';

class TransactionConfigDialog extends StatelessWidget {
  const TransactionConfigDialog({
    super.key,
    required this.title,
    required this.hasChanges,
    required this.onSave,
    required this.child,
  });

  final String title;
  final bool hasChanges;
  final bool Function()? onSave;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final save = onSave;
    return DiscardChangesScope(
      hasChanges: hasChanges,
      locked: false,
      child: Dialog(
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    Semantics(
                      namesRoute: true,
                      header: true,
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    child,
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: OverflowBar(
                alignment: MainAxisAlignment.end,
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: Text(
                      MaterialLocalizations.of(context).cancelButtonLabel,
                    ),
                  ),
                  TextButton(
                    onPressed: save == null
                        ? null
                        : () {
                            if (save()) Navigator.of(context).pop();
                          },
                    child: Text(
                      AppLocalizations.of(context).transactionConfigEditSave,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
