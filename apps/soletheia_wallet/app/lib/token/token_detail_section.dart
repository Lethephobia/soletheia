import 'package:material_ui/material_ui.dart';

class TokenDetailSection extends StatelessWidget {
  const TokenDetailSection({super.key, required this.children});

  static const _fieldSpacing = 12.0;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DefaultTextStyle.merge(
      style: theme.textTheme.bodyLarge?.copyWith(
        color: theme.colorScheme.onSurface,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _fieldSpacing,
        children: children,
      ),
    );
  }
}
