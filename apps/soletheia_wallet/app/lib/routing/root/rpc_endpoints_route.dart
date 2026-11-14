part of '../router.dart';

class RpcEndpointsRoute extends RelativeGoRouteData with $RpcEndpointsRoute {
  const RpcEndpointsRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const RpcEndpointsView();
  }
}

const _rpcEndpointsRoute = TypedRelativeGoRoute<RpcEndpointsRoute>(
  path: 'rpc-endpoints',
  routes: [_rpcEndpointEditRoute],
);
