import 'package:material_ui/material_ui.dart';

class ProgramIdlDefinitionLink extends StatelessWidget {
  const ProgramIdlDefinitionLink({
    super.key,
    required this.name,
    required this.onOpen,
  });

  final String name;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () => onOpen(name),
      child: Text(
        name,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontFamily: 'Menlo',
          fontFamilyFallback: const ['monospace'],
          color: theme.colorScheme.primary,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}
