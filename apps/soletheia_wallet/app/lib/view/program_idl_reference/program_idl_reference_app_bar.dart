import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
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
    final (name, available) = ref.watch(
      programDetailViewModelProvider(programId).select(
        (state) => (state.referenceProgramName, state.idl.value != null),
      ),
    );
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
            name ?? programId,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actions: [
        if (available) ...[
          IconButton(
            tooltip: l10n.programIdlOverview,
            onPressed: () => const ProgramIdlOverviewRoute().open(context),
            icon: const Icon(Icons.info_outline),
          ),
          IconButton(
            tooltip: l10n.programIdlViewJson,
            onPressed: () => ProgramIdlJsonRoute.open(context),
            icon: const Icon(Icons.data_object),
          ),
        ],
      ],
    );
  }
}
