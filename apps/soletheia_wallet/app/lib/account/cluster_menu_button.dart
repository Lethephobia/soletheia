import 'package:application/network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../network.dart';

class ClusterMenuButton extends ConsumerWidget {
  const ClusterMenuButton({super.key});

  static const _sheetMinimumPadding = EdgeInsets.only(bottom: 16);

  static Future<void> showSheet(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final selected = await showModalBottomSheet<Cluster>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, child) {
            final current = ref.watch(currentClusterProvider).value;
            return SafeArea(
              top: false,
              minimum: _sheetMinimumPadding,
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final cluster in Cluster.values)
                    ListTile(
                      title: Text(clusterLabel(l10n, cluster)),
                      trailing: cluster == current
                          ? const Icon(Icons.check)
                          : null,
                      onTap: () => Navigator.pop(sheetContext, cluster),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
    if (context.mounted && selected != null) {
      await _select(context, ref, selected);
    }
  }

  static Future<void> _select(
    BuildContext context,
    WidgetRef ref,
    Cluster cluster,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(currentClusterProvider.notifier).select(cluster);
    } on Exception {
      if (messenger.mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.switchClusterFailure)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(currentClusterProvider).value;
    final l10n = AppLocalizations.of(context);
    return SubmenuButton(
      leadingIcon: const Icon(Icons.hub_outlined),
      menuChildren: [
        for (final cluster in Cluster.values)
          MenuItemButton(
            leadingIcon: cluster == current ? const Icon(Icons.check) : null,
            onPressed: () => _select(context, ref, cluster),
            child: Text(clusterLabel(l10n, cluster)),
          ),
      ],
      child: Text(l10n.switchClusterLabel),
    );
  }
}
