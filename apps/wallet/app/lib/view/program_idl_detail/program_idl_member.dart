import 'package:material_ui/material_ui.dart';

import '../../responsive.dart';

class ProgramIdlMember extends StatelessWidget {
  const ProgramIdlMember({
    super.key,
    required this.name,
    required this.docs,
    this.supportingText,
    this.details,
  });

  static const _bodyGap = 8.0;
  static const _bodyPadding = EdgeInsetsDirectional.fromSTEB(16, 0, 24, 12);

  final String name;
  final List<String> docs;
  final Widget? supportingText;
  final Widget? details;

  @override
  Widget build(BuildContext context) {
    final tile = ListTile(title: Text(name), subtitle: supportingText);
    if (docs.isEmpty && details == null) return tile;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        tile,
        Padding(
          padding: _bodyPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _bodyGap,
            children: [
              if (docs.isNotEmpty)
                DetailValueText(
                  docs.join('\n'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ?details,
            ],
          ),
        ),
      ],
    );
  }
}
