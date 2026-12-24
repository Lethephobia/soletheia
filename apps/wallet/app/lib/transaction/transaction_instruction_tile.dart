import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../program/program_avatar.dart';
import '../routing/transaction_history.dart';
import '../token/token_detail_tile.dart';
import 'transaction_index_label.dart';
import 'transaction_instruction_item.dart';

class TransactionInstructionTile extends StatelessWidget {
  const TransactionInstructionTile({
    super.key,
    required this.signature,
    required this.item,
    required this.isFirst,
    required this.isLast,
    this.caller,
  });

  final String signature;
  final TransactionInstructionItem item;
  final bool isFirst;
  final bool isLast;
  final String? caller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final index = item.index;
    final inner = item.innerIndex;
    final fallback = inner == null
        ? l10n.transactionDetailInstruction(index)
        : l10n.transactionDetailInnerInstruction(item.displayIndex);
    return TokenDetailTile(
      isFirst: isFirst,
      isLast: isLast,
      leading: ProgramAvatar(logo: item.program.logo),
      title: Text(
        item.instructionName ?? fallback,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      titleSuffix: TransactionIndexLabel(item.displayIndex),
      subtitle: Text(
        item.program.name?.value ??
            l10n.transactionDetailProgram(
              item.instruction.programIdIndex.value,
            ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () {
        TransactionInstructionDetailRoute(
          signature: signature,
          position: caller == null ? item.position : '$caller,${item.position}',
        ).open(context);
      },
    );
  }
}
