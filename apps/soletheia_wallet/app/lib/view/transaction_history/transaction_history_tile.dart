import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/transaction_history.dart';
import '../../transaction/transaction_history_labels.dart';

class TransactionHistoryTile extends StatelessWidget {
  const TransactionHistoryTile({
    super.key,
    required this.entry,
    required this.selected,
    required this.isFirst,
    required this.isLast,
  });

  final TransactionHistoryEntry entry;
  final bool selected;
  final bool isFirst;
  final bool isLast;

  static const _outerCorner = Radius.circular(16);
  static const _spacing = 12.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final signature = entry.signature.toBase58();
    final failed = entry.err != null;
    final timestamp = entry.blockTime?.value;
    final memo = entry.memo?.value;
    final confirmation = TransactionHistoryLabels.confirmation(
      l10n,
      entry.confirmationStatus,
    );

    return Material(
      color: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.vertical(
        top: isFirst ? _outerCorner : Radius.zero,
        bottom: isLast ? _outerCorner : Radius.zero,
      ),
      child: ListTile(
        selected: selected,
        selectedTileColor: colors.secondaryContainer,
        selectedColor: colors.onSecondaryContainer,
        iconColor: failed ? colors.error : colors.onSurfaceVariant,
        onTap: () => TransactionDetailRoute(signature: signature).go(context),
        leading: Icon(
          failed ? Icons.error_outline : Icons.check_circle_outline,
        ),
        title: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Tooltip(
            message: signature,
            excludeFromSemantics: true,
            child: Text(
              signature,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: _spacing,
              children: [
                Text(
                  failed
                      ? l10n.transactionHistoryFailed
                      : l10n.transactionHistorySucceeded,
                ),
                if (confirmation != null) Text(confirmation),
                Text(l10n.transactionHistorySlot(entry.slot.value)),
                if (timestamp != null)
                  Text(TransactionHistoryLabels.timestamp(context, timestamp)),
              ],
            ),
            if (memo != null && memo.isNotEmpty)
              Text(memo, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
