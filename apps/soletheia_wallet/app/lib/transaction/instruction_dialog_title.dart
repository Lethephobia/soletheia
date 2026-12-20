import 'package:material_ui/material_ui.dart';

import '../responsive.dart';
import 'transaction_index_label.dart';

class InstructionDialogTitle extends StatelessWidget {
  const InstructionDialogTitle({
    super.key,
    required this.title,
    required this.index,
    required this.program,
  });

  final String title;
  final int? index;
  final String program;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final supporting = theme.textTheme.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return WrappingTitle(
      title: Text(title),
      suffix: DefaultTextStyle.merge(
        style: supporting,
        child: switch (index) {
          final position? => TransactionIndexLabel(
            position.toString(),
            suffix: program,
          ),
          null => Text(program),
        },
      ),
    );
  }
}
