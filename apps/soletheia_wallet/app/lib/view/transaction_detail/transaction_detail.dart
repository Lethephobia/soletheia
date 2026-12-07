import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../clipboard.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token/token_detail_field.dart';
import '../../transaction/transaction_history_labels.dart';

class TransactionDetail extends StatelessWidget {
  const TransactionDetail({super.key, required this.entry});

  static const _padding = EdgeInsets.all(16);
  static const _spacing = 16.0;
  final TransactionHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final confirmation = TransactionHistoryLabels.confirmation(
      l10n,
      entry.confirmationStatus,
    );
    final error = entry.err;
    return ListView(
      key: PageStorageKey(entry.signature),
      primary: false,
      padding: DetailPane.contentPaddingOf(context, _padding),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _spacing,
          children: [
            TokenDetailField(
              label: l10n.transactionDetailSignature,
              value: CopyableValue(
                value: entry.signature.toBase58(),
                color: Theme.of(context).colorScheme.surfaceContainerLowest,
                copyFailureMessage: l10n.addressCopyError,
                copyTooltip: l10n.transactionDetailCopySignature,
                copiedMessage: l10n.transactionDetailSignatureCopied,
              ),
            ),
            TokenDetailField(
              label: l10n.transactionDetailStatus,
              value: Text(
                error == null
                    ? l10n.transactionHistorySucceeded
                    : l10n.transactionHistoryFailed,
              ),
            ),
            if (confirmation != null)
              TokenDetailField(
                label: l10n.transactionDetailConfirmation,
                value: Text(confirmation),
              ),
            TokenDetailField(
              label: l10n.transactionDetailSlot,
              value: Text(entry.slot.value.toString()),
            ),
            if (entry.transactionIndex case final index?)
              TokenDetailField(
                label: l10n.transactionDetailIndex,
                value: Text(index.value.toString()),
              ),
            if (entry.blockTime case final time?)
              TokenDetailField(
                label: l10n.transactionDetailBlockTime,
                value: Text(
                  TransactionHistoryLabels.timestamp(context, time.value),
                ),
              ),
            if (entry.memo case final memo? when memo.value.isNotEmpty)
              TokenDetailField(
                label: l10n.transactionDetailMemo,
                value: Text(memo.value),
              ),
            if (error != null)
              TokenDetailField(
                label: l10n.transactionDetailError,
                value: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(switch (error) {
                      NamedTransactionExecutionError(:final kind) => kind,
                      InstructionExecutionError(
                        :final instructionIndex,
                        :final kind,
                        :final customCode,
                      ) =>
                        [
                          l10n.transactionDetailInstructionError(
                            instructionIndex.value,
                            kind,
                          ),
                          if (customCode != null)
                            l10n.transactionDetailCustomErrorCode(
                              customCode.value,
                            ),
                        ].join('\n'),
                    }),
                    if (error.detailsJson case final json?)
                      DetailSelectionArea(child: Text(json)),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
