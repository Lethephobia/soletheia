import 'package:material_ui/material_ui.dart';

import 'transaction_instruction_field_tooltip.dart';

class TransactionInstructionFieldLabel extends StatelessWidget {
  const TransactionInstructionFieldLabel({
    super.key,
    required this.name,
    required this.docs,
    this.type,
  });

  final String name;
  final List<String> docs;
  final String? type;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    final description = docs.join('\n').trim();
    final heading = Text.rich(
      TextSpan(
        text: name,
        children: [
          if (type case final type?) ...[
            const TextSpan(text: ' · '),
            TextSpan(
              text: type,
              style: const TextStyle(
                fontFamily: 'Menlo',
                fontFamilyFallback: ['monospace'],
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ],
      ),
      style: theme.textTheme.labelMedium?.copyWith(color: color),
    );
    if (description.isEmpty) {
      return Padding(padding: const EdgeInsets.only(bottom: 4), child: heading);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: heading),
        TransactionInstructionFieldTooltip(
          name: name,
          description: description,
        ),
      ],
    );
  }
}
