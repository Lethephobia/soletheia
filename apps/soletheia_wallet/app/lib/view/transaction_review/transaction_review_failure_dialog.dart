import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'transaction_review_logs.dart';

class TransactionReviewFailureDialog extends StatelessWidget {
  const TransactionReviewFailureDialog({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final simulation = switch (error) {
      TransactionReviewExecutionFailed(:final simulation) => simulation,
      _ => null,
    };
    final message = switch (error) {
      TransactionReviewBuildFailed(
        cause: NoTransactionInstructions(),
      ) =>
        l10n.transactionReviewEmpty,
      InvalidReviewDestination(:final index) =>
        l10n.transferCheckedReviewInvalid(index.value),
      TransactionReviewDestinationFailed(
        cause: TransferCheckedDestinationDerivationFailed(),
      ) =>
        l10n.transferCheckedDerivationFailed,
      TransactionReviewDestinationFailed() ||
      TransactionReviewBlockhashFailed() ||
      TransactionReviewSimulationFailed() => l10n.transactionReviewRpc,
      TransactionReviewBuildFailed(
        cause: TransactionTooLarge(:final size, :final maximum),
      ) =>
        l10n.transactionReviewTooLarge(
          formatDecimal(size.toString(), l10n.localeName),
          formatDecimal(maximum.toString(), l10n.localeName),
        ),
      TransactionReviewBuildFailed() => l10n.transactionReviewBuild,
      TransactionReviewExecutionFailed() => switch (simulation?.err) {
        InstructionExecutionError(
          :final instructionIndex,
          :final kind,
          :final customCode,
        ) =>
          l10n.transactionDetailInstructionError(
            instructionIndex.value,
            customCode == null
                ? kind
                : l10n.transactionDetailCustomErrorCode(customCode.value),
          ),
        NamedTransactionExecutionError(:final kind) => kind,
        null => l10n.transactionReviewUnexpected,
      },
      TransactionReviewDraftFailed(:final cause) => switch (cause) {
        DuplicateMaxTransfer() => l10n.transactionReviewMaxDuplicate,
        MaxTransferToSelf() => l10n.transactionReviewMaxSelf,
        InsufficientMaxTransferBalance() =>
          l10n.transactionReviewMaxInsufficient,
        MissingMaxTransferBalance() ||
        MissingAccountCreationCost() => l10n.transactionReviewIncomplete,
      },
      ReviewMaxAmountChanged() => l10n.transactionReviewMaxChanged,
      MissingReviewFee() ||
      InvalidReviewBalances() ||
      TransactionReviewConfigFailed() => l10n.transactionReviewIncomplete,
      _ => l10n.transactionReviewUnexpected,
    };
    return AlertDialog(
      scrollable: true,
      title: Text(
        simulation == null
            ? l10n.transactionReviewFailure
            : l10n.transactionReviewExecutionFailed,
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Text(message),
          if (simulation?.logs case final logs? when logs.isNotEmpty)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              leading: const Icon(Icons.terminal),
              title: Text(l10n.transactionReviewLogs),
              children: [TransactionReviewLogs(logs: logs)],
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.transactionReviewClose),
        ),
      ],
    );
  }
}
