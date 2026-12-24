import 'package:material_ui/material_ui.dart';

class ProgramIdlJsonLines extends StatelessWidget {
  const ProgramIdlJsonLines({super.key, required this.lines});

  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      fontFamily: 'Menlo',
      fontFamilyFallback: const ['monospace'],
      color: theme.colorScheme.onSurface,
    );
    return SliverList.builder(
      itemCount: lines.length,
      itemBuilder: (context, index) => Text(lines[index], style: style),
    );
  }
}
