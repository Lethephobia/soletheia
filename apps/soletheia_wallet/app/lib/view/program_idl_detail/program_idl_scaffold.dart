import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../routing/program_idl_reference.dart';
import '../../shell/program_idl_reference.dart';

class ProgramIdlScaffold extends StatelessWidget {
  const ProgramIdlScaffold({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.leading,
  });

  static const _padding = EdgeInsets.all(16);
  static const _height = 72.0;
  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final reference = context
        .findAncestorWidgetOfExactType<ProgramIdlReferenceShell>();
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
        actions: [
          if (!wide || reference == null)
            IconButton(
              tooltip: AppLocalizations.of(context).programIdlViewJson,
              onPressed: () => ProgramIdlJsonRoute.open(context),
              icon: const Icon(Icons.data_object),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          primary: false,
          padding: DetailPane.contentPaddingOf(context, _padding),
          child: SizedBox(width: double.infinity, child: body),
        ),
      ),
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
