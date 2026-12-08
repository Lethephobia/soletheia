import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token/token_field_label.dart';
import 'transaction_instruction_argument_tile.dart';

class TransactionInstructionArguments extends StatelessWidget {
  const TransactionInstructionArguments({super.key, required this.arguments});

  final List<DecodedInstructionArgument> arguments;

  static const _gap = 2.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TokenFieldLabel(l10n.transactionInstructionArguments),
        if (arguments.isEmpty)
          Text(l10n.transactionInstructionNoArguments)
        else
          Column(
            spacing: _gap,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, argument) in arguments.indexed)
                TransactionInstructionArgumentTile(
                  argument: argument,
                  isFirst: index == 0,
                  isLast: index == arguments.length - 1,
                ),
            ],
          ),
      ],
    );
  }
}
