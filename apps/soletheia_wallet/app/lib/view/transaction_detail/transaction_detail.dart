import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../clipboard.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token/format_decimal_amount.dart';
import '../../token/sol_amount_label.dart';
import '../../token/token_detail_field.dart';
import '../../token/token_field_label.dart';
import '../../transaction/transaction_history_labels.dart';
import '../../transaction/transaction_instruction_item.dart';
import '../../transaction/transaction_instruction_tile.dart';
import 'transaction_account_card.dart';

class TransactionDetail extends StatelessWidget {
  const TransactionDetail({
    super.key,
    required this.entry,
    required this.transaction,
    required this.instructions,
    required this.tokenBalanceChanges,
    required this.tokenSymbols,
  });

  static const _padding = EdgeInsets.all(16);
  static const _spacing = 16.0;
  static const _rowGap = SizedBox(height: 2);
  static const _instructionGap = SizedBox(height: 8);

  final TransactionHistoryEntry entry;
  final AsyncValue<Transaction?> transaction;
  final List<TransactionInstructionItem> instructions;
  final Map<TransactionAccountIndex, List<TransactionTokenBalanceChange>>
  tokenBalanceChanges;
  final Map<MintAccountAddress, TokenSymbol> tokenSymbols;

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
      for (final (index, account) in value.accounts.indexed) ...[
        if (index > 0) const SizedBox(height: 8),
        TransactionAccountCard(
          account: account,
          index: TransactionAccountIndex(index),
          solChange: value.meta?.solBalanceChangeAt(
            TransactionAccountIndex(index),
          ),
          tokenChanges:
              tokenBalanceChanges[TransactionAccountIndex(index)] ?? const [],
          symbols: tokenSymbols,
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final confirmation = TransactionHistoryLabels.confirmation(
      l10n,
      entry.confirmationStatus,
    );
    final detail = transaction.asData?.value;
    final signatures = detail?.signatures ?? [entry.signature];
    final meta = detail?.meta;
    final config = detail?.transactionConfig;
    final limit = config?.computeUnitLimit;
    String formatUnits(BigInt units) {
      return formatDecimalAmount(units.toString(), l10n.localeName);
    }

    final error = meta == null ? entry.err : meta.err;
    return ListView(
      key: PageStorageKey(entry.signature),
      primary: false,
      padding: DetailPane.contentPaddingOf(context, _padding),
      children: [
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
                  copyFailureMessage:
                      l10n.transactionDetailCopySignatureFailure,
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
            if (meta != null)
              TokenDetailField(
                label: l10n.transactionDetailFee,
                value: SolAmountLabel(lamports: meta.fee),
              ),
            if (config?.priorityFee case final fee?)
              TokenDetailField(
                label: l10n.transactionDetailPriorityFee,
                value: SolAmountLabel(lamports: fee),
              ),
            if (meta?.computeUnitsConsumed case final consumed?)
              TokenDetailField(
                label: l10n.transactionDetailComputeUnitsConsumed,
                value: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.transactionComputeAmount(
                        formatUnits(consumed.value),
                      ),
                    ),
                    if (limit != null)
                      Text(
                        l10n.transactionDetailComputeLimitSupporting(
                          formatUnits(limit.value),
                        ),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              )
            else if (limit != null)
              TokenDetailField(
                label: l10n.transactionDetailComputeUnitLimit,
                value: Text(
                  l10n.transactionComputeAmount(formatUnits(limit.value)),
                ),
              ),
            if (meta?.costUnits case final cost?)
              TokenDetailField(
                label: l10n.transactionDetailCostUnits,
                value: Text(
                  l10n.transactionComputeAmount(formatUnits(cost.value)),
                ),
              ),
            if (config?.loadedAccountsDataSizeLimit case final bytes?)
              TokenDetailField(
                label: l10n.transactionDetailLoadedAccountsDataSizeLimit,
                value: Text(l10n.transactionResourceBytes(bytes.value)),
              ),
            if (config?.heapSize case final bytes?)
              TokenDetailField(
                label: l10n.transactionDetailHeapSize,
                value: Text(l10n.transactionResourceBytes(bytes.value)),
              ),
            if (detail != null)
              TokenDetailField(
                label: l10n.transactionDetailVersion,
                value: Text(switch (detail.version) {
                  TransactionVersion.legacy =>
                    l10n.transactionDetailLegacyVersion,
                  TransactionVersion.v0 ||
                  TransactionVersion.v1 => detail.version.name,
                }),
              ),
            TokenDetailField(
              label: l10n.transactionDetailSlot,
              value: Text((detail?.slot ?? entry.slot).value.toString()),
            ),
            if (entry.transactionIndex case final index?)
              TokenDetailField(
                label: l10n.transactionDetailIndex,
                value: Text(index.value.toString()),
              ),
            if (detail?.blockTime ?? entry.blockTime case final time?)
              TokenDetailField(
                label: l10n.transactionDetailBlockTime,
                value: Text(
                  TransactionHistoryLabels.timestamp(time.value),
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
        const SizedBox(height: _spacing),
        ...switch (transaction) {
          AsyncData(value: final value?) => _sections(l10n, value),
          AsyncLoading() || AsyncError(retrying: true) => [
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
      ],
    );
  }
}
