import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';

abstract final class TransactionHistoryLabels {
  static String? confirmation(
    AppLocalizations l10n,
    TransactionConfirmationStatus? status,
  ) {
    return switch (status) {
      TransactionConfirmationStatus.finalized =>
        l10n.transactionHistoryFinalized,
      TransactionConfirmationStatus.confirmed =>
        l10n.transactionHistoryConfirmed,
      TransactionConfirmationStatus.processed =>
        l10n.transactionHistoryProcessed,
      null => null,
    };
  }

  static String timestamp(BuildContext context, DateTime timestamp) {
    final material = MaterialLocalizations.of(context);
    final local = timestamp.toLocal();
    return AppLocalizations.of(context).transactionHistoryTimestamp(
      material.formatCompactDate(local),
      material.formatTimeOfDay(
        TimeOfDay.fromDateTime(local),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      ),
    );
  }
}
