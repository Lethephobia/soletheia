import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

class TransactionSubmissionFailureDialog extends StatelessWidget {
  const TransactionSubmissionFailureDialog({
    super.key,
    required this.error,
    required this.unknown,
  });

  final Object error;
  final bool unknown;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final message = switch (error) {
      TransactionSubmitSignerMismatch() ||
      IncompleteTransactionSignatures() => l10n.transactionReviewSignerMismatch,
      TransactionSubmitSigningFailed(cause: TransactionSigningUnsupported()) =>
        l10n.transactionReviewSigningUnsupported,
      TransactionSubmitSigningFailed() => l10n.transactionReviewSigningFailed,
      TransactionSubmitSendFailed(:final cause) => switch (cause) {
        TransactionPreflightFailed() => l10n.transactionReviewPreflightFailed,
        TransactionSendRejected() => l10n.transactionReviewRejected,
        TransactionSendOutcomeUnknown() => l10n.transactionReviewUnknownMessage,
      },
      _ => l10n.transactionReviewUnknownMessage,
    };
    return AlertDialog(
      scrollable: true,
      title: Text(
        unknown ? l10n.transactionReviewUnknown : l10n.transactionReviewNotSent,
      ),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            unknown
                ? l10n.transactionSubmissionHistory
                : l10n.transactionReviewClose,
          ),
        ),
      ],
    );
  }
}
