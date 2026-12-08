import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/transaction_history.dart';
import '../../transaction/transaction_history_labels.dart';
import 'transaction_history_timestamp.dart';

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
  static const _avatarRadius = 18.0;
  static final _lineBreaks = RegExp(r'[\r\n\u2028\u2029]+');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final signature = entry.signature.toBase58();
    final failed = entry.err != null;
    final outcome = failed
        ? l10n.transactionHistoryFailed
        : l10n.transactionHistorySucceeded;
    final timestamp = entry.blockTime?.value;
    final memo = entry.memo?.value.replaceAll(_lineBreaks, ' ').trim();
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
        onTap: () => TransactionDetailRoute(signature: signature).go(context),
        leading: CircleAvatar(
          radius: _avatarRadius,
          backgroundColor: failed
              ? colors.errorContainer
              : colors.surfaceContainerLowest,
          foregroundColor: failed
              ? colors.onErrorContainer
              : colors.onSurfaceVariant,
          child: Icon(failed ? Icons.close : Icons.check),
        ),
        title: Text(signature, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: timestamp == null
            ? null
            : TransactionHistoryTimestamp(
                timestamp: timestamp,
                selected: selected,
              ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              confirmation == null
                  ? outcome
                  : l10n.transactionHistoryStatus(outcome, confirmation),
            ),
            if (memo != null && memo.isNotEmpty)
              Text(memo, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
