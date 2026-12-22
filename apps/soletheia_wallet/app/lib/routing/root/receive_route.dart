part of '../router.dart';

class ReceiveRoute extends RelativeGoRouteData with $ReceiveRoute {
  const ReceiveRoute({this.tokenAccount});

  final String? tokenAccount;

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ReceiveView(tokenAccount: tokenAccount);
  }
}

const _receiveRoute = TypedRelativeGoRoute<ReceiveRoute>(path: 'receive');
