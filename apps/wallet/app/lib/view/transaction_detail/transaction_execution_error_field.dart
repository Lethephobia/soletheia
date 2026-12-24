import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../token/token_detail_field.dart';

class TransactionExecutionErrorField extends StatelessWidget {
  const TransactionExecutionErrorField({super.key, required this.error});

  final TransactionExecutionError error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.error,
    );
    return TokenDetailField(
      label: l10n.transactionDetailExecutionError,
      value: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          switch (error) {
            NamedTransactionExecutionError(:final kind) => DetailValueText(
              kind,
              style: style,
            ),
            InstructionExecutionError(
              :final instructionIndex,
              :final kind,
              :final customCode,
            ) =>
              DetailValueText.parts(
                l10n.transactionDetailInstructionError(
                  instructionIndex.value,
                  customCode == null
                      ? kind
                      : l10n.transactionDetailCustomErrorCode(customCode.value),
                ),
                values: [
                  instructionIndex.value.toString(),
                  customCode?.value.toString() ?? kind,
                ],
                style: style,
              ),
          },
          if (error.detailsJson case final json?)
            DetailSelectionArea(child: Text(json)),
        ],
      ),
    );
  }
}
