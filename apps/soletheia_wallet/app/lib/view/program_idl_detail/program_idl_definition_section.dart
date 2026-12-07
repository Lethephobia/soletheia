import 'package:material_ui/material_ui.dart';

class ProgramIdlDefinitionSection extends StatelessWidget {
  const ProgramIdlDefinitionSection({
    super.key,
    required this.title,
    required this.children,
  });

  static const _gap = 12.0;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _gap,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        for (final (index, child) in children.indexed) ...[
          if (index > 0) const Divider(height: 1),
          child,
        ],
      ],
    );
  }
}
