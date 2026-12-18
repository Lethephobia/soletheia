import 'package:application/program.dart';
import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../account/account_list_tile.dart';
import '../../clipboard.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token/token_detail_field.dart';
import '../../token/token_detail_section.dart';
import '../../token/token_field_label.dart';
import '../../transaction/transaction_account_tile.dart';
import '../../transaction/transaction_index_label.dart';
import '../../transaction/transaction_instruction_item.dart';
import '../../transaction/transaction_instruction_tile.dart';
import '../../transaction/transaction_logs_button.dart';
import 'transaction_instruction_arguments.dart';
import 'transaction_instruction_field_label.dart';
import 'transaction_instruction_idl_tile.dart';

class TransactionInstructionFields extends StatelessWidget {
  const TransactionInstructionFields({
    super.key,
    required this.signature,
    required this.position,
    required this.item,
    required this.transaction,
    required this.invocations,
    required this.decoded,
  });

  static const _padding = EdgeInsets.all(16);
  static const _gap = SizedBox(height: 12);
  static const _rowGap = SizedBox(height: 2);
  static const _sectionDivider = Divider(height: 32);

  final String signature;
  final String position;
  final TransactionInstructionItem item;
  final Transaction transaction;
  final List<TransactionInstructionItem> invocations;
  final DecodedInstruction? decoded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final instruction = item.instruction;
    final description = decoded?.definition.docs.join('\n').trim() ?? '';
    final accounts = instruction.accounts;
    final arguments = decoded?.arguments;
    final roles = decoded?.accounts;
    final namedCount = roles?.length ?? 0;
    final hasRemaining = roles != null && namedCount < accounts.length;
    return ListView(
      primary: false,
      padding: DetailPane.contentPaddingOf(context, _padding),
      children: [
        TransactionLogsButton(signature: signature, position: item.position),
        TokenDetailSection(
          children: [
            if (description.isNotEmpty) Text(description),
            TokenDetailField(
              label: l10n.transactionInstructionProgram,
              value: AccountListTile(
                address: item.programId,
                fallbackProgramName: item.programName,
                titleSuffix: TransactionIndexLabel(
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
                    formatDecimal(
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
            if (arguments == null)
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
        if (arguments != null && arguments.isNotEmpty) ...[
          _sectionDivider,
          TransactionInstructionArguments(arguments: arguments),
        ],
        _sectionDivider,
        if (roles != null)
          for (final (position, role) in roles.indexed) ...[
            if (position > 0) _gap,
            TransactionInstructionFieldLabel(name: role.name, docs: role.docs),
            TransactionAccountTile(
              transaction: transaction,
              index: accounts[position],
            ),
          ],
        if (accounts.isEmpty || namedCount < accounts.length) ...[
          if (namedCount > 0) _gap,
          if (hasRemaining)
            TransactionInstructionFieldLabel(
              name: l10n.transactionInstructionRemainingAccounts,
              docs: [
                if (decoded?.definition case CodamaIdlInstruction(
                  :final remainingAccounts,
                ))
                  for (final group in remainingAccounts) ...group.docs,
              ],
            )
          else
            TokenFieldLabel(l10n.transactionInstructionAccounts),
          if (accounts.isEmpty) Text(l10n.transactionDetailNoAccounts),
          for (var i = namedCount; i < accounts.length; i++) ...[
            if (i > namedCount) _rowGap,
            TransactionAccountTile(
              transaction: transaction,
              index: accounts[i],
              isFirst: i == namedCount,
              isLast: i == accounts.length - 1,
            ),
          ],
        ],
      ],
    );
  }
}
