import 'package:application/network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'cluster_switch_list_tile.dart';
import 'cluster_switch_view_model.dart';

class ClusterSwitchView extends ConsumerWidget {
  const ClusterSwitchView({super.key});

  static const _padding = EdgeInsets.fromLTRB(24, 16, 24, 24);
  static const _gap = SizedBox(height: 2);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(clusterSwitchViewModelProvider);
    final model = ref.read(clusterSwitchViewModelProvider.notifier);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.clusterSwitchTitle),
      contentPadding: _padding,
      content: switch ((state.current, state.endpoints)) {
        (AsyncData(), AsyncData(value: final urls)) => RadioGroup<Cluster>(
          groupValue: state.selected,
          onChanged: model.select,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final cluster in Cluster.values) ...[
                if (cluster != Cluster.values.first) _gap,
                ClusterSwitchListTile(
                  cluster: cluster,
                  endpoint: urls[cluster]!,
                  selected: cluster == state.selected,
                  enabled: !state.isSaving,
                ),
              ],
            ],
          ),
        ),
        (AsyncError(), _) || (_, AsyncError()) => TextButton(
          onPressed: model.retry,
          child: Text(l10n.clusterSwitchRetry),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
      actions: [
        TextButton(
          onPressed: state.isSaving ? null : () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        TextButton(
          onPressed: !state.canApply
              ? null
              : () async {
                  try {
                    if (!await model.apply()) return;
                  } on Exception {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.switchClusterFailure)),
                      );
                    }
                    return;
                  }
                  if (context.mounted &&
                      ModalRoute.of(context)?.isCurrent == true) {
                    Navigator.pop(context);
                  }
                },
          child: Text(l10n.clusterSwitchApply),
        ),
      ],
    );
  }
}
