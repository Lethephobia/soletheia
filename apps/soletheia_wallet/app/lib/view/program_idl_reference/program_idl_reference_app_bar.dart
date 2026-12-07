import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../program.dart';
import '../../responsive.dart';
import '../../routing/program_idl_reference.dart';
import '../program_detail/program_detail_view_model.dart';

class ProgramIdlReferenceAppBar extends ConsumerWidget
    implements PreferredSizeWidget {
  const ProgramIdlReferenceAppBar({super.key, required this.programId});

  static const _height = 72.0;
  final String programId;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = ref.watch(
      programDetailViewModelProvider(programId)
          .select((value) => value.displayInfo.name?.value.trim()),
    );
    final idl = ref.watch(programIdlViewModelProvider(programId)).value;
    final available = idl != null;
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    return AppBar(
      notificationPredicate: (_) => false,
      leading: BackButton(
        onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
      ),
      toolbarHeight: _height,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.programIdlTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            name == null || name.isEmpty ? idl?.name?.value ?? programId : name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actions: [
        if (available && !wide)
          IconButton(
            tooltip: l10n.programIdlOverview,
            onPressed: () {
              const ProgramIdlOverviewRoute().goRelative(context);
            },
            icon: const Icon(Icons.info_outline),
          ),
        if (available)
          if (wide)
            TextButton.icon(
              onPressed: () => ProgramIdlJsonRoute.open(context),
              icon: const Icon(Icons.code),
              label: Text(l10n.programIdlViewJson),
            )
          else
            IconButton(
              tooltip: l10n.programIdlViewJson,
              onPressed: () => ProgramIdlJsonRoute.open(context),
              icon: const Icon(Icons.code),
            ),
      ],
    );
  }
}
