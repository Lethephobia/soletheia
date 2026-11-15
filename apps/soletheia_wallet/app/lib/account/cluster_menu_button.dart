import 'package:application/network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../network.dart';

class ClusterMenuButton extends ConsumerWidget {
  const ClusterMenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(currentClusterProvider).value;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final currentCluster = ref.read(currentClusterProvider.notifier);
    return SubmenuButton(
      leadingIcon: const Icon(Icons.hub_outlined),
      menuChildren: [
        for (final cluster in Cluster.values)
          MenuItemButton(
            leadingIcon: cluster == current ? const Icon(Icons.check) : null,
            onPressed: () async {
              try {
                await currentCluster.select(cluster);
              } on Exception {
                if (messenger.mounted) {
                  messenger.showSnackBar(
                    SnackBar(content: Text(l10n.switchClusterFailure)),
                  );
                }
              }
            },
            child: Text(clusterLabel(l10n, cluster)),
          ),
      ],
      child: Text(l10n.switchClusterLabel),
    );
  }
}
