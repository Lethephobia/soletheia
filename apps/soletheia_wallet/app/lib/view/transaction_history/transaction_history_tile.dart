import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/transaction_history.dart';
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
  static final _lineBreaks = RegExp(r'[\r\n\u2028\u2029]+');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final signature = entry.signature.toBase58();
    final slot = formatDecimal(entry.slot.value.toString(), l10n.localeName);
    final failed = entry.err != null;
    final timestamp = entry.blockTime?.value;
    final preview = entry.memos
        .map((memo) => memo.value.replaceAll(_lineBreaks, ' ').trim())
        .where((text) => text.isNotEmpty)
        .join(' · ');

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
        onTap: () => TransactionDetailRoute(signature: signature).open(context),
        leading: Icon(
          failed ? Icons.close : Icons.check,
          semanticLabel: failed
              ? l10n.transactionHistoryFailed
              : l10n.transactionHistorySucceeded,
          size: 24,
          color: failed ? colors.error : colors.primary,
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
              switch (entry.transactionIndex) {
                null => l10n.transactionHistorySlot(slot),
                final index => l10n.transactionHistorySlotAndIndex(
                  slot,
                  formatDecimal(index.value.toString(), l10n.localeName),
                ),
              },
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (preview.isNotEmpty)
              Text(preview, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
