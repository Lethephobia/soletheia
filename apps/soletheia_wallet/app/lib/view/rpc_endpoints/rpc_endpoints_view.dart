import 'package:application/network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../network.dart';
import '../../routing/root.dart';
import '../settings/settings_list_tile.dart';

class RpcEndpointsView extends ConsumerWidget {
  const RpcEndpointsView({super.key});

  static const _maxWidth = 560.0;
  static const _padding = 24.0;
  static const _spacing = 2.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.rpcEndpointsTitle)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: switch (ref.watch(rpcEndpointsProvider)) {
              AsyncData(:final value) => ListView.separated(
                padding: const EdgeInsets.all(_padding),
                itemCount: Cluster.values.length,
                separatorBuilder: (_, _) => const SizedBox(height: _spacing),
                itemBuilder: (context, index) {
                  final cluster = Cluster.values[index];
                  return SelectionArea(
                    child: SettingsListTile(
                      title: clusterLabel(l10n, cluster),
                      subtitle: value[cluster]!.value.toString(),
                      trailingIcon: Icons.edit_outlined,
                      isFirst: index == 0,
                      isLast: index == Cluster.values.length - 1,
                      onTap: () {
                        RpcEndpointEditRoute(cluster: cluster)
                            .goRelative(context);
                      },
                    ),
                  );
                },
              ),
              AsyncError() => Text(l10n.rpcEndpointsLoadFailure),
              AsyncLoading() => const LinearProgressIndicator(),
            },
          ),
        ),
      ),
    );
  }
}
