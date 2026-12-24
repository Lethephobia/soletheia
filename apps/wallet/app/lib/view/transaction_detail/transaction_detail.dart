import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../clipboard.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token/sol_amount_label.dart';
import '../../token/token_detail_field.dart';
import '../../token/token_field_label.dart';
import '../../transaction/transaction_account_item.dart';
import '../../transaction/transaction_balance_changes.dart';
import '../../transaction/transaction_account_tile.dart';
import '../../transaction/transaction_instruction_item.dart';
import '../../transaction/transaction_instruction_tile.dart';
import '../../transaction/transaction_logs_button.dart';
import 'transaction_block_field.dart';
import 'transaction_execution_error_field.dart';

class TransactionDetail extends StatelessWidget {
  const TransactionDetail({
    super.key,
    required this.entry,
    required this.error,
    required this.transaction,
    required this.instructions,
    required this.accounts,
  });

  static const _padding = EdgeInsets.all(16);
  static const _spacing = 16.0;
  static const _sectionDivider = Divider(height: _spacing * 2);
  static const _rowGap = SizedBox(height: 2);
  static const _instructionGap = SizedBox(height: 8);

  final TransactionHistoryEntry entry;
  final TransactionExecutionError? error;
  final AsyncValue<Transaction?> transaction;
  final List<TransactionInstructionItem> instructions;
  final List<TransactionAccountItem> accounts;

  List<Widget> _sections(AppLocalizations l10n, Transaction value) {
    final signature = value.signature.toBase58();
    return [
      TokenFieldLabel(l10n.transactionDetailInstructions),
      if (value.instructions.isNotEmpty &&
          value.meta?.innerInstructions == null) ...[
        Text(l10n.transactionDetailInnerInstructionsUnavailable),
        _instructionGap,
      ],
      if (value.instructions.isEmpty)
        Text(l10n.transactionDetailNoInstructions),
      for (final (position, item) in instructions.indexed) ...[
        if (position > 0) _rowGap,
        TransactionInstructionTile(
          signature: signature,
          item: item,
          isFirst: position == 0,
          isLast: position == instructions.length - 1,
        ),
      ],
      const SizedBox(height: _spacing),
      TokenFieldLabel(l10n.transactionDetailAccounts),
      for (final (position, item) in accounts.indexed) ...[
        if (position > 0) _rowGap,
        TransactionAccountTile(
          transaction: value,
          index: item.index,
          isPrevious: item.isPrevious,
          trailing: item.tokenChange == null && item.solChange == null
              ? null
              : TransactionBalanceChanges(item: item),
          isFirst: position == 0,
          isLast: position == accounts.length - 1,
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final supportingStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final detail = transaction.asData?.value;
    final signatures = detail?.signatures ?? [entry.signature];
    final memos = entry.memos
        .where((memo) => memo.value.trim().isNotEmpty)
        .toList();
    final meta = detail?.meta;
    final config = detail?.transactionConfig;
    final limit = config?.computeUnitLimit;
    String formatUnits(BigInt units) {
      return formatDecimal(units.toString(), l10n.localeName);
    }

    final priorityFee = config?.priorityFee;
    final resources = <Widget>[
      if (detail != null)
        TokenDetailField(
          label: l10n.transactionDetailSizeAndLimit,
          value: DetailValueText.numbers(
            l10n.transactionDetailSizeAndLimitValue(
              detail.serializedSize.value,
              detail.version.sizeLimit.value,
            ),
          ),
        ),
      if (meta?.computeUnitsConsumed case final consumed?)
        TokenDetailField(
          label: limit == null
              ? l10n.transactionDetailComputeUnitsConsumed
              : l10n.transactionDetailComputeUnitsConsumedAndLimit,
          value: DetailValueText.numbers(
            limit == null
                ? l10n.transactionComputeAmount(formatUnits(consumed.value))
                : l10n.transactionDetailComputeUnitsConsumedAndLimitValue(
                    formatUnits(consumed.value),
                    formatUnits(limit.value),
                  ),
          ),
        )
      else if (limit != null)
        TokenDetailField(
          label: l10n.transactionDetailComputeUnitLimit,
          value: DetailValueText.numbers(
            l10n.transactionComputeAmount(formatUnits(limit.value)),
          ),
        ),
      if (meta?.costUnits case final cost?)
        TokenDetailField(
          label: l10n.transactionDetailCostUnits,
          value: DetailValueText.numbers(
            l10n.transactionComputeAmount(formatUnits(cost.value)),
          ),
        ),
      if (config?.loadedAccountsDataSizeLimit case final bytes?)
        TokenDetailField(
          label: l10n.transactionDetailLoadedAccountsDataSizeLimit,
          value: DetailValueText.numbers(
            l10n.transactionResourceBytes(bytes.value),
          ),
        ),
      if (detail?.heapSize case final bytes?)
        TokenDetailField(
          label: l10n.transactionDetailHeapSize,
          value: DetailValueText.numbers(
            l10n.transactionResourceBytes(bytes.value),
          ),
        ),
    ];
    final children = <Widget>[
      TransactionLogsButton(signature: entry.signature.toBase58()),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _spacing,
        children: [
          for (final (index, signature) in signatures.indexed)
            TokenDetailField(
              label: switch (index) {
                0 when signatures.length == 1 =>
                  l10n.transactionDetailIdSignature,
                0 => l10n.transactionDetailIdSignerSignature,
                _ => l10n.transactionDetailSignerSignature(index),
              },
              value: CopyableValue(
                value: signature.toBase58(),
                copyFailureMessage: l10n.transactionDetailCopySignatureFailure,
                copyTooltip: l10n.transactionDetailCopySignature,
                copiedMessage: l10n.transactionDetailSignatureCopied,
              ),
            ),
          if (detail != null)
            TokenDetailField(
              label: l10n.transactionDetailRecentBlockhash,
              value: CopyableValue(
                value: detail.recentBlockhash.toBase58(),
                copyFailureMessage:
                    l10n.transactionDetailCopyRecentBlockhashFailure,
                copyTooltip: l10n.transactionDetailCopyRecentBlockhash,
                copiedMessage: l10n.transactionDetailRecentBlockhashCopied,
              ),
            ),
          if (error case final error?)
            TransactionExecutionErrorField(error: error),
          TransactionBlockField(
            blockTime: detail?.blockTime ?? entry.blockTime,
            slot: detail?.slot ?? entry.slot,
            transactionIndex: entry.transactionIndex,
          ),
          if (meta != null)
            TokenDetailField(
              label: l10n.transactionDetailFee,
              value: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SolAmountLabel(selectable: true, lamports: meta.fee),
                  if (priorityFee != null)
                    DetailValueText.numbers(
                      l10n.transactionDetailPriorityFeeSupporting(
                        l10n.tokenLamports(formatUnits(priorityFee.value)),
                      ),
                      style: supportingStyle,
                    ),
                ],
              ),
            )
          else if (priorityFee != null)
            TokenDetailField(
              label: l10n.transactionDetailPriorityFee,
              value: SolAmountLabel(selectable: true, lamports: priorityFee),
            ),
          if (memos.isNotEmpty)
            TokenDetailField(
              label: l10n.transactionDetailMemos(memos.length),
              value: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  for (final memo in memos) DetailValueText(memo.value),
                ],
              ),
            ),
        ],
      ),
      if (resources.isNotEmpty) ...[
        _sectionDivider,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _spacing,
          children: resources,
        ),
        _sectionDivider,
      ] else
        const SizedBox(height: _spacing),
      ...switch (transaction) {
        AsyncData(value: final value?) => _sections(l10n, value),
        AsyncLoading() || AsyncError(error: TransactionReadFailed()) => [
          DetailProgressIndicator(
            semanticsLabel: l10n.transactionDetailLoading,
          ),
        ],
        AsyncError(error: UnsupportedTransactionVersion()) => [
          Text(l10n.transactionDetailUnsupportedVersion),
        ],
        AsyncData() ||
        AsyncError() => [Text(l10n.transactionDetailNotAvailable)],
      },
    ];
    return ListView(
      key: PageStorageKey(entry.signature),
      primary: false,
      padding: _padding,
      children: [
        for (final child in children) DetailPaneContent(child: child),
      ],
    );
  }
}
