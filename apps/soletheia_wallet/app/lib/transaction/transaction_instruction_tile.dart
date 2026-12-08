import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../routing/transaction_history.dart';
import '../token/token_detail_tile.dart';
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

  static const _avatarRadius = 18.0;
  static const _numberPadding = EdgeInsets.all(4);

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
        : l10n.transactionDetailInnerInstruction(index, inner);
    return TokenDetailTile(
      isFirst: isFirst,
      isLast: isLast,
      leading: CircleAvatar(
        radius: _avatarRadius,
        child: Padding(
          padding: _numberPadding,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('#${item.position}'),
          ),
        ),
      ),
      title: Text(
        item.programName?.value ??
            l10n.transactionDetailProgram(
              item.instruction.programIdIndex.value,
            ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        item.instructionName ?? fallback,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () {
        TransactionInstructionDetailRoute(
          signature: signature,
          position: caller == null ? item.position : '$caller,${item.position}',
        ).go(context);
      },
    );
  }
}
