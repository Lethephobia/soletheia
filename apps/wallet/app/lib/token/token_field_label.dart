import 'package:material_ui/material_ui.dart';

class TokenFieldLabel extends StatelessWidget {
  const TokenFieldLabel(this.label, {super.key});

  static const _bottomPadding = EdgeInsets.only(bottom: 4);
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: _bottomPadding,
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
