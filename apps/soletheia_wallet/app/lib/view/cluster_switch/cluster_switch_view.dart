import 'package:application/network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../network.dart';
import 'cluster_switch_list_tile.dart';

class ClusterSwitchView extends ConsumerStatefulWidget {
  const ClusterSwitchView({super.key});

  @override
  ConsumerState<ClusterSwitchView> createState() => _ClusterSwitchViewState();
}

class _ClusterSwitchViewState extends ConsumerState<ClusterSwitchView> {
  static const _padding = EdgeInsets.fromLTRB(24, 16, 24, 24);
  static const _gap = SizedBox(height: 2);
  Cluster? _pending;
  bool _saving = false;

  Future<void> _apply(Cluster cluster) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(currentClusterProvider.notifier).select(cluster);
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).switchClusterFailure),
        ),
      );
      return;
    }
    if (mounted && ModalRoute.of(context)?.isCurrent == true) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final endpoints = ref.watch(rpcEndpointsProvider);
    final current = ref.watch(currentClusterProvider);
    final selected = _pending ?? current.value;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.clusterSwitchTitle),
      contentPadding: _padding,
      content: switch ((current, endpoints)) {
        (AsyncData(), AsyncData(value: final urls)) => RadioGroup<Cluster>(
          groupValue: selected,
          onChanged: (cluster) => setState(() => _pending = cluster),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final cluster in Cluster.values) ...[
                if (cluster != Cluster.values.first) _gap,
                ClusterSwitchListTile(
                  cluster: cluster,
                  endpoint: urls[cluster]!,
                  selected: cluster == selected,
                  enabled: !_saving,
                ),
              ],
            ],
          ),
        ),
        (AsyncError(), _) || (_, AsyncError()) => TextButton(
          onPressed: () {
            if (current.hasError) ref.invalidate(currentClusterProvider);
            if (endpoints.hasError) ref.invalidate(rpcEndpointsProvider);
          },
          child: Text(l10n.clusterSwitchRetry),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        TextButton(
          onPressed:
              _saving ||
                  endpoints is! AsyncData ||
                  selected == null ||
                  selected == current.value
              ? null
              : () => _apply(selected),
          child: Text(l10n.clusterSwitchApply),
        ),
      ],
    );
  }
}
