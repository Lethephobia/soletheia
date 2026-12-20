import 'package:material_ui/material_ui.dart';

import '../../clipboard.dart';
import '../../l10n.dart';
import '../../responsive.dart';

class TransactionReviewLogs extends StatelessWidget {
  const TransactionReviewLogs({super.key, required this.logs});

  final List<String> logs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final text = logs.join('\n');
    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: CopyValueButton(
              value: text,
              copyTooltip: l10n.transactionLogsCopy,
              copiedMessage: l10n.transactionLogsCopied,
              copyFailureMessage: l10n.transactionLogsCopyFailure,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: DetailSelectionArea(
              child: Text(
                text,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
