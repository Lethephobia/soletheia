import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../account/account_list_tile.dart';
import '../../clipboard.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token/format_decimal_amount.dart';
import '../../token/token_detail_field.dart';
import '../../token/token_detail_section.dart';
import '../../token/token_field_label.dart';
import '../../transaction/transaction_account_tile.dart';
import '../../transaction/transaction_index_label.dart';
import '../../transaction/transaction_instruction_item.dart';
import '../../transaction/transaction_instruction_tile.dart';
import 'transaction_instruction_arguments.dart';
import 'transaction_instruction_idl_tile.dart';

class TransactionInstructionFields extends StatelessWidget {
  const TransactionInstructionFields({
    super.key,
    required this.signature,
    required this.position,
    required this.item,
    required this.accounts,
    required this.invocations,
    required this.decoded,
  });

  static const _padding = EdgeInsets.all(16);
  static const _gap = SizedBox(height: 12);
  static const _rowGap = SizedBox(height: 2);

  final String signature;
  final String position;
  final TransactionInstructionItem item;
  final List<({TransactionAccountIndex index, TransactionAccount account})>
  accounts;
  final List<TransactionInstructionItem> invocations;
  final DecodedInstruction? decoded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final instruction = item.instruction;
    return ListView(
      primary: false,
      padding: DetailPane.contentPaddingOf(context, _padding),
      children: [
        TokenDetailSection(
          children: [
            TokenDetailField(
              label: l10n.transactionInstructionProgram,
              value: AccountListTile(
                address: item.programId,
                fallbackProgramName: item.programName,
                trailing: TransactionIndexLabel(
                  instruction.programIdIndex.value.toString(),
                ),
              ),
            ),
            if ((item.idl, decoded) case (final idl?, final data?))
              TokenDetailField(
                label: l10n.transactionInstructionIdl,
                value: TransactionInstructionIdlTile(
                  programId: item.programId,
                  source: idl.source,
                  definition: data.definition,
                ),
              ),
            if (item.computeUnitsConsumed case final units?)
              TokenDetailField(
                label: l10n.transactionInstructionComputeUnitsConsumed,
                value: Text(
                  l10n.transactionComputeAmount(
                    formatDecimalAmount(
                      units.value.toString(),
                      l10n.localeName,
                    ),
                  ),
                ),
              ),
            if (instruction.stackHeight case final height?)
              TokenDetailField(
                label: l10n.transactionDetailStackHeight,
                value: Text(height.value.toString()),
              ),
            if (decoded?.arguments case final arguments?)
              TransactionInstructionArguments(arguments: arguments)
            else
              TokenDetailField(
                label: l10n.transactionDetailInstructionData,
                value: instruction.data.bytes.isEmpty
                    ? Text(l10n.transactionDetailNoData)
                    : CopyableValue(
                        value: instruction.data.toBase58(),
                        copyTooltip: l10n.transactionDetailCopyData,
                        copiedMessage: l10n.transactionDetailDataCopied,
                        copyFailureMessage:
                            l10n.transactionDetailCopyDataFailure,
                      ),
              ),
          ],
        ),
        if (invocations.isNotEmpty) ...[
          _gap,
          TokenFieldLabel(l10n.transactionInstructionCpi),
          for (final (index, call) in invocations.indexed) ...[
            if (index > 0) _rowGap,
            TransactionInstructionTile(
              signature: signature,
              caller: position,
              item: call,
              isFirst: index == 0,
              isLast: index == invocations.length - 1,
            ),
          ],
        ],
        _gap,
        TokenFieldLabel(l10n.transactionInstructionAccounts),
        if (accounts.isEmpty) Text(l10n.transactionDetailNoAccounts),
        for (final (position, entry) in accounts.indexed) ...[
          if (position > 0) _rowGap,
          TransactionAccountTile(
            account: entry.account,
            index: entry.index.value,
            isFirst: position == 0,
            isLast: position == accounts.length - 1,
          ),
        ],
      ],
    );
  }
}
