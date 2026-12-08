import 'package:material_ui/material_ui.dart';

class ProgramIdlMember extends StatelessWidget {
  const ProgramIdlMember({
    super.key,
    required this.name,
    required this.docs,
    this.supportingText,
  });

  static const _docsPadding = EdgeInsetsDirectional.fromSTEB(16, 0, 24, 12);

  final String name;
  final List<String> docs;
  final Widget? supportingText;

  @override
  Widget build(BuildContext context) {
    final tile = ListTile(title: Text(name), subtitle: supportingText);
    if (docs.isEmpty) return tile;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        tile,
        Padding(
          padding: _docsPadding,
          child: Text(
            docs.join('\n'),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
