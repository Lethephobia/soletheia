import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../token/token_detail_field.dart';
import '../../transaction/transaction_history_labels.dart';

class TransactionStatusField extends StatelessWidget {
  const TransactionStatusField({
    super.key,
    required this.error,
    required this.confirmationStatus,
  });

  final TransactionExecutionError? error;
  final TransactionConfirmationStatus? confirmationStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final error = this.error;
    return TokenDetailField(
      label: l10n.transactionDetailStatus,
      value: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 4,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(
                  error == null ? Icons.check : Icons.close,
                  color: error == null ? colors.primary : colors.error,
                  size: 18,
                ),
              ),
              Flexible(
                child: Text(
                  TransactionHistoryLabels.status(
                    l10n,
                    failed: error != null,
                    confirmationStatus: confirmationStatus,
                  ),
                ),
              ),
            ],
          ),
          if (error != null)
            Text(
              switch (error) {
                NamedTransactionExecutionError(:final kind) => kind,
                InstructionExecutionError(
                  :final instructionIndex,
                  :final kind,
                  :final customCode,
                ) =>
                  l10n.transactionDetailInstructionError(
                    instructionIndex.value,
                    customCode == null
                        ? kind
                        : l10n.transactionDetailCustomErrorCode(
                            customCode.value,
                          ),
                  ),
              },
              style: theme.textTheme.bodyMedium?.copyWith(color: colors.error),
            ),
          if (error?.detailsJson case final json?)
            DetailSelectionArea(child: Text(json)),
        ],
      ),
    );
  }
}
