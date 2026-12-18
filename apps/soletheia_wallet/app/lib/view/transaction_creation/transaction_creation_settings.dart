import 'package:application/account.dart';
import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../routing/root.dart';
import '../settings/settings_list_tile.dart';

class TransactionCreationSettings extends StatelessWidget {
  const TransactionCreationSettings({
    super.key,
    required this.feePayer,
    required this.config,
  });

  final AccountAddress? feePayer;
  final TransactionConfigDraft? config;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final heading = theme.textTheme.titleSmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final payer = feePayer;
    final settings = config;
    final fee = settings?.priorityFee;
    final heap = settings?.heapSize;
    final rows = [
      if (settings != null) ...[
        (
          TransactionConfigField.computeUnitLimit,
          l10n.transactionCreationComputeUnitLimit,
          switch (settings.computeUnitLimit) {
            AutoComputeUnitLimit() => l10n.transactionCreationConfigAuto,
            FixedComputeUnitLimit(:final value) =>
              l10n.transactionComputeAmount(
                formatDecimal(
                  value.value.toString(),
                  l10n.localeName,
                ),
              ),
          },
        ),
        (
          TransactionConfigField.loadedAccountsDataSizeLimit,
          l10n.transactionCreationLoadedAccountsDataSizeLimit,
          switch (settings.loadedAccountsDataSizeLimit) {
            AutoLoadedAccountsDataSizeLimit() =>
              l10n.transactionCreationConfigAuto,
            FixedLoadedAccountsDataSizeLimit(:final value) =>
              l10n.transactionResourceBytes(value.value),
          },
        ),
        (
          TransactionConfigField.priorityFee,
          l10n.transactionCreationPriorityFee,
          fee == null
              ? l10n.transactionCreationConfigUnset
              : l10n.tokenLamports(
                  formatDecimal(
                    fee.value.toString(),
                    l10n.localeName,
                  ),
                ),
        ),
        (
          TransactionConfigField.heapSize,
          l10n.transactionCreationHeapSize,
          heap == null
              ? l10n.transactionCreationConfigUnset
              : l10n.transactionResourceBytes(heap.value),
        ),
      ],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.transactionCreationFeePayer, style: heading),
        const SizedBox(height: 8),
        if (payer == null)
          const Center(child: CircularProgressIndicator())
        else
          Material(
            color: colors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                spacing: 16,
                children: [
                  AccountAddressAvatar(address: payer),
                  Expanded(
                    child: Text(
                      payer.toBase58(),
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 24),
        Text(l10n.transactionCreationMessageConfig, style: heading),
        const SizedBox(height: 8),
        Column(
          spacing: 2,
          children: [
            for (final (index, (field, label, value)) in rows.indexed)
              SettingsListTile(
                title: label,
                trailing: LayoutBuilder(
                  builder: (context, constraints) {
                    return ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth * 0.5,
                      ),
                      child: Text(
                        value,
                        textAlign: TextAlign.end,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  },
                ),
                isFirst: index == 0,
                isLast: index == rows.length - 1,
                onTap: () {
                  TransactionConfigEditRoute(field: field).push<void>(context);
                },
              ),
          ],
        ),
      ],
    );
  }
}
