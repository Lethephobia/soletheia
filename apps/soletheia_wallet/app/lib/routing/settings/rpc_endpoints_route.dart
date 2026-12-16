part of '../router.dart';

class RpcEndpointsRoute extends RelativeGoRouteData with $RpcEndpointsRoute {
  const RpcEndpointsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const RpcEndpointsView();
  }
}

const _rpcEndpointsRoute = TypedRelativeGoRoute<RpcEndpointsRoute>(
  path: 'rpc-endpoints',
  routes: [_rpcEndpointEditRoute, _licensesRoute],
);
