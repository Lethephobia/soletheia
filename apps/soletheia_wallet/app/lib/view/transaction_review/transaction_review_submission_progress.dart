import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

class TransactionReviewSubmissionProgress extends StatelessWidget {
  const TransactionReviewSubmissionProgress({
    super.key,
    required this.status,
    required this.onViewHistory,
  });

  final TransactionSubmissionStatus? status;
  final VoidCallback? onViewHistory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final label = switch (status) {
      null => l10n.transactionReviewSubmittingLabel,
      PendingTransactionSubmission() => l10n.transactionSubmissionPending,
      ConfirmedTransactionSubmission() => l10n.transactionHistoryConfirmed,
      FinalizedTransactionSubmission() => l10n.transactionHistoryFinalized,
      ExpiredTransactionSubmission() => l10n.transactionSubmissionExpired,
    };
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: status is ExpiredTransactionSubmission
                      ? theme.colorScheme.error
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (onViewHistory case final viewHistory?)
              OutlinedButton(
                onPressed: viewHistory,
                child: Text(l10n.transactionSubmissionHistory),
              ),
          ],
        ),
      ),
    );
  }
}
