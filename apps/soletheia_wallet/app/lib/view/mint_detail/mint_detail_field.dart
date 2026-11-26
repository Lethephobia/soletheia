import 'package:material_ui/material_ui.dart';

class MintDetailField extends StatelessWidget {
  const MintDetailField({super.key, required this.label, required this.value});

  static const _spacing = 4.0;

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: _spacing,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        value,
      ],
    );
  }
}
