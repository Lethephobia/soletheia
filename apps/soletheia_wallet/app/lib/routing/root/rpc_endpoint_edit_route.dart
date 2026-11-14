part of '../router.dart';

class RpcEndpointEditRoute extends RelativeGoRouteData
    with $RpcEndpointEditRoute {
  const RpcEndpointEditRoute({required this.cluster});

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  final Cluster cluster;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return _RpcEndpointEditPage(key: state.pageKey, cluster: cluster);
  }
}

class _RpcEndpointEditPage extends Page<void> {
  const _RpcEndpointEditPage({required super.key, required this.cluster});

  final Cluster cluster;

  @override
  Route<void> createRoute(BuildContext context) {
    return DialogRoute<void>(
      context: context,
      settings: this,
      useSafeArea: false,
      builder: (_) => RpcEndpointEditView(cluster: cluster),
    );
  }
}

const _rpcEndpointEditRoute = TypedRelativeGoRoute<RpcEndpointEditRoute>(
  path: ':cluster/edit',
);
