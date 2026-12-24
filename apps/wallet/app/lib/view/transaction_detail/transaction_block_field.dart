import 'package:application/network.dart';
import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../token/token_detail_field.dart';
import '../../transaction/transaction_history_labels.dart';

class TransactionBlockField extends StatelessWidget {
  const TransactionBlockField({
    super.key,
    required this.blockTime,
    required this.slot,
    required this.transactionIndex,
  });

  final BlockTime? blockTime;
  final Slot slot;
  final TransactionIndex? transactionIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final time = blockTime;
    final number = formatDecimal(slot.value.toString(), l10n.localeName);
    final index = switch (transactionIndex) {
      final index? => formatDecimal(index.value.toString(), l10n.localeName),
      null => null,
    };
    final supporting = switch ((time, index)) {
      (null, null) => null,
      (null, final index?) => l10n.transactionDetailIndex(index),
      (_, null) => l10n.transactionDetailSlotValue(number),
      (_, final index?) => l10n.transactionDetailSlotAndIndex(number, index),
    };
    return TokenDetailField(
      label: time == null
          ? l10n.transactionDetailSlot
          : l10n.transactionDetailBlockTime,
      value: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DetailValueText(
            time == null
                ? number
                : TransactionHistoryLabels.timestamp(time.value),
          ),
          if (supporting != null)
            DetailValueText.numbers(
              supporting,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
