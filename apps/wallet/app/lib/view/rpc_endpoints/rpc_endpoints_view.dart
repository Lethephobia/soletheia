import 'package:application/network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../routing/root.dart';
import '../settings/settings_list_tile.dart';
import 'rpc_endpoints_view_model.dart';

class RpcEndpointsView extends ConsumerWidget {
  const RpcEndpointsView({super.key});

  static const _maxWidth = 560.0;
  static const _maxHostWidthFraction = 0.45;
  static const _padding = EdgeInsets.all(24);
  static const _panePadding = EdgeInsets.all(16);
  static const _spacing = 2.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final surface = Theme.of(context).colorScheme.surface;
    final body = switch (ref.watch(rpcEndpointsViewModelProvider)) {
      AsyncData(:final value) => ListView.separated(
        key: ValueKey(wide),
        primary: wide ? false : null,
        padding: wide ? _panePadding : _padding,
        itemCount: value.length,
        separatorBuilder: (_, _) => const SizedBox(height: _spacing),
        itemBuilder: (context, index) {
          final (:cluster, :endpoint) = value[index];
          return DetailPaneContent(
            child: SettingsListTile(
              title: clusterLabel(l10n, cluster),
              subtitle: switch (cluster) {
                Cluster.mainnet => l10n.rpcEndpointsMainnetDescription,
                Cluster.devnet => l10n.rpcEndpointsDevnetDescription,
                Cluster.testnet => l10n.rpcEndpointsTestnetDescription,
              },
              trailing: LayoutBuilder(
                builder: (context, constraints) {
                  return ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth * _maxHostWidthFraction,
                    ),
                    child: Text(
                      endpoint.value.host,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                    ),
                  );
                },
              ),
              isFirst: index == 0,
              isLast: index == value.length - 1,
              onTap: () {
                RpcEndpointEditRoute(cluster: cluster).goRelative(context);
              },
            ),
          );
        },
      ),
      AsyncError() || AsyncLoading() => Center(
        child: CircularProgressIndicator(
          semanticsLabel: l10n.rpcEndpointsLoading,
        ),
      ),
    };
    final scaffold = Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        backgroundColor: surface,
        scrolledUnderElevation: 0,
        title: Text(l10n.rpcEndpointsTitle),
      ),
      body: SafeArea(
        child: wide
            ? body
            : Align(
                alignment: Alignment.topLeft,
                child: SizedBox(width: _maxWidth, child: body),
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
