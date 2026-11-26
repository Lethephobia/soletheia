import 'package:material_ui/material_ui.dart';

class TokenSectionHeading extends StatelessWidget {
  const TokenSectionHeading(this.title, {super.key});

  static const _padding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
  static const _radius = BorderRadius.vertical(top: Radius.circular(16));

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      borderRadius: _radius,
      child: Padding(
        padding: _padding,
        child: Semantics(
          header: true,
          child: Text(title, style: theme.textTheme.titleSmall),
        ),
      ),
    );
  }
}
