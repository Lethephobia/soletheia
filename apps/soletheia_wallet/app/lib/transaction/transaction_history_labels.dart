import 'package:application/transaction.dart';

import '../l10n.dart';

abstract final class TransactionHistoryLabels {
  static String accountRoles(
    AppLocalizations l10n,
    TransactionAccount account,
    int index, {
    bool includeImpliedSigner = true,
  }) {
    return [
      if (index == 0) l10n.transactionDetailFeePayer,
      if (account.signer && (index != 0 || includeImpliedSigner))
        l10n.transactionDetailSigner,
      account.writable
          ? l10n.transactionDetailWritable
          : l10n.transactionDetailReadOnly,
      if (account.source == TransactionAccountSource.lookupTable)
        l10n.transactionDetailLookupTable,
    ].join(' · ');
  }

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

  static String timestamp(DateTime timestamp) {
    final local = timestamp.toLocal();
    final offset = local.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final hours = offset.abs().inHours.toString().padLeft(2, '0');
    final minutes = (offset.abs().inMinutes % Duration.minutesPerHour)
        .toString()
        .padLeft(2, '0');
    final seconds = local.toIso8601String().split('.').first;
    return '$seconds$sign$hours:$minutes';
  }
}
