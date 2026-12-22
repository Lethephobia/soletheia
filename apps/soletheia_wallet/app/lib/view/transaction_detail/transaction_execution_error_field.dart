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
    return TokenDetailField(
      label: l10n.transactionDetailExecutionError,
      value: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
          if (error.detailsJson case final json?)
            DetailSelectionArea(child: Text(json)),
        ],
      ),
    );
  }
}
