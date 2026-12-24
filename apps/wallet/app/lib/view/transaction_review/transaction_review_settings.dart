import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../token/token_detail_field.dart';
import '../../token/token_detail_section.dart';

class TransactionReviewSettings extends StatelessWidget {
  const TransactionReviewSettings({
    super.key,
    required this.review,
  });

  final TransactionReview review;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final supporting = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final simulation = review.simulation;
    final config = review.config;
    String number(BigInt value) {
      return formatDecimal(value.toString(), l10n.localeName);
    }

    final resources = [
      (
        l10n.transactionReviewCompute,
        switch (simulation.unitsConsumed) {
          null => null,
          final units => l10n.transactionComputeAmount(number(units.value)),
        },
        switch (config.computeUnitLimit) {
          null => null,
          final limit => l10n.transactionComputeAmount(number(limit.value)),
        },
      ),
      (
        l10n.transactionReviewData,
        switch (simulation.loadedAccountsDataSize) {
          null => null,
          final size => l10n.transactionResourceBytes(size.value),
        },
        switch (config.loadedAccountsDataSizeLimit) {
          null => null,
          final limit => l10n.transactionResourceBytes(limit.value),
        },
      ),
    ];
    return TokenDetailSection(
      spacing: 16,
      children: [
        for (final (label, used, limit) in resources)
          if (used != null || limit != null)
            TokenDetailField(
              label: label,
              value: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (used != null) DetailValueText.numbers(used),
                  if (limit != null)
                    DetailValueText.numbers(
                      l10n.transactionReviewLimit(limit),
                      style: used == null ? null : supporting,
                    ),
                ],
              ),
            ),
        if (config.heapSize case final heap?)
          TokenDetailField(
            label: l10n.transactionCreationHeapSize,
            value: DetailValueText.numbers(
              l10n.transactionResourceBytes(heap.value),
            ),
          ),
      ],
    );
  }
}
