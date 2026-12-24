import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import 'transaction_instruction_argument_field.dart';

class TransactionInstructionArguments extends StatelessWidget {
  const TransactionInstructionArguments({super.key, required this.arguments});

  final List<DecodedInstructionArgument> arguments;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        for (final argument in arguments)
          TransactionInstructionArgumentField(argument: argument),
      ],
    );
  }
}
