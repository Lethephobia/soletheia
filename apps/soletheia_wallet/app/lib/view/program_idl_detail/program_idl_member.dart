import 'package:material_ui/material_ui.dart';

class ProgramIdlMember extends StatelessWidget {
  const ProgramIdlMember({
    super.key,
    required this.name,
    required this.docs,
    this.value,
  });

  static const _gap = 12.0;
  static const _lineGap = 4.0;
  final String name;
  final List<String> docs;
  final Widget? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _lineGap,
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: _gap,
            runSpacing: _lineGap,
            children: [
              Text(name, style: theme.textTheme.titleSmall),
              ?value,
            ],
          ),
        ),
        if (docs.isNotEmpty)
          Text(
            docs.join('\n'),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
