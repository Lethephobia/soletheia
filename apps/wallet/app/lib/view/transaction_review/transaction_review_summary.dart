import 'package:application/network.dart';
import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../clipboard.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token/sol_amount_label.dart';
import '../../token/token_detail_field.dart';
import 'transaction_review_logs_button.dart';
import 'transaction_review_settings.dart';

class TransactionReviewSummary extends StatelessWidget {
  const TransactionReviewSummary({
    super.key,
    required this.review,
    required this.cluster,
    required this.canOpenLogs,
    this.signature,
    this.action,
  });

  final TransactionReview review;
  final Cluster cluster;
  final bool canOpenLogs;
  final TransactionSignature? signature;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final supporting = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final simulation = review.simulation;
    final config = review.config;
    final clusterName = clusterLabel(l10n, cluster);
    final slot = formatDecimal(
      simulation.contextSlot.value.toString(),
      l10n.localeName,
    );
    String number(BigInt value) {
      return formatDecimal(value.toString(), l10n.localeName);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        TokenDetailField(
          label: l10n.transactionReviewSlot,
          value: Row(
            spacing: 16,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DetailValueText(
                      slot,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(clusterName, style: supporting),
                  ],
                ),
              ),
              if (simulation.logs case final logs? when logs.isNotEmpty)
                TransactionReviewLogsButton(logs: logs, enabled: canOpenLogs),
            ],
          ),
        ),
        if (simulation.fee case final fee?)
          TokenDetailField(
            label: l10n.transactionReviewFee,
            value: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SolAmountLabel(selectable: true, lamports: fee),
                if (config.priorityFee case final priority?)
                  DetailValueText.numbers(
                    l10n.transactionReviewIncludedPriority(
                      l10n.tokenLamports(number(priority.value)),
                    ),
                    style: supporting,
                  ),
              ],
            ),
          ),
        TransactionReviewSettings(review: review),
        if (signature case final id?)
          TokenDetailField(
            label: l10n.transactionDetailIdSignature,
            value: DetailSelectionArea(
              child: CopyableValue(
                value: id.toBase58(),
                copyFailureMessage: l10n.transactionDetailCopySignatureFailure,
                copyTooltip: l10n.transactionDetailCopySignature,
                copiedMessage: l10n.transactionDetailSignatureCopied,
              ),
            ),
          ),
        if (action case final button?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: button,
            ),
          ),
      ],
    );
  }
}
