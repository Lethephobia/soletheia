import 'package:material_ui/material_ui.dart';

import '../../responsive.dart';

class ProgramIdlScaffold extends StatelessWidget {
  const ProgramIdlScaffold({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.leading,
  });

  static const _height = 72.0;
  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;
    final scaffold = Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        backgroundColor: surface,
        scrolledUnderElevation: 0,
        leading: leading,
        toolbarHeight: subtitle == null ? null : _height,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            if (subtitle case final label?)
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
      body: SafeArea(child: body),
    );
    if (!wide) return scaffold;
    return Card.filled(
      color: surface,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: scaffold,
    );
  }
}
