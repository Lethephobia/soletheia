import 'package:material_ui/material_ui.dart';

import '../../responsive.dart';

class ProgramIdlSearchGroup extends StatelessWidget {
  const ProgramIdlSearchGroup({
    super.key,
    this.heading,
    required this.children,
  });

  final String? heading;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (heading case final title?)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ...children,
      ],
    );
    if (Bp.of(context) == Bp.compact) return content;
    return Material(
      color: theme.colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(4),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }
}
