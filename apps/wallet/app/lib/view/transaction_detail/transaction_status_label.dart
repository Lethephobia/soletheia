import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

class TransactionStatusLabel extends StatelessWidget {
  const TransactionStatusLabel({
    super.key,
    required this.failed,
    required this.confirmationStatus,
  });

  final bool failed;
  final TransactionConfirmationStatus? confirmationStatus;

  static final _parts = RegExp(r'\{outcome\}|\{confirmation\}|[^{]+');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final outcome = failed
        ? l10n.transactionHistoryFailed
        : l10n.transactionHistorySucceeded;
    final outcomeStyle = TextStyle(
      color: failed ? colors.error : colors.primary,
    );
    final confirmation = switch (confirmationStatus) {
      TransactionConfirmationStatus.finalized => TextSpan(
        text: l10n.transactionHistoryFinalized,
        style: TextStyle(color: colors.tertiary),
      ),
      TransactionConfirmationStatus.confirmed => TextSpan(
        text: l10n.transactionHistoryConfirmed,
      ),
      TransactionConfirmationStatus.processed => TextSpan(
        text: l10n.transactionHistoryProcessed,
      ),
      null => null,
    };
    if (confirmation == null) return Text(outcome, style: outcomeStyle);

    // Let the localized message determine the order and separator.
    final pattern = l10n.transactionHistoryStatus(
      '{outcome}',
      '{confirmation}',
    );
    return Text.rich(
      TextSpan(
        children: [
          for (final match in _parts.allMatches(pattern))
            switch (match[0]) {
              '{outcome}' => TextSpan(text: outcome, style: outcomeStyle),
              '{confirmation}' => confirmation,
              final separator => TextSpan(text: separator),
            },
        ],
      ),
      style: TextStyle(color: colors.onSurfaceVariant),
    );
  }
}
