part of '../router.dart';

class ReceiveRoute extends RelativeGoRouteData with $ReceiveRoute {
  const ReceiveRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const ReceiveView();
  }
}

const _receiveRoute = TypedRelativeGoRoute<ReceiveRoute>(path: 'receive');
