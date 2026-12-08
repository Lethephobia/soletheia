import 'package:application/program.dart';
import 'package:material_ui/material_ui.dart';

import '../../program/program_idl_type_formatter.dart';

class ProgramIdlTypeLabel extends StatelessWidget {
  const ProgramIdlTypeLabel({
    super.key,
    required this.type,
    required this.names,
    required this.onOpen,
  });

  final ProgramIdlType type;
  final Set<String> names;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium?.copyWith(
      fontFamily: 'Menlo',
      fontFamilyFallback: const ['monospace'],
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Text.rich(
      TextSpan(
        children: [
          for (final (text, linked) in ProgramIdlTypeFormatter.parts(type))
            if (linked && names.contains(text))
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: InkWell(
                  onTap: () => onOpen(text),
                  child: Text(
                    text,
                    style: style?.copyWith(
                      color: theme.colorScheme.primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              )
            else
              TextSpan(text: text),
        ],
      ),
      style: style,
    );
  }
}
