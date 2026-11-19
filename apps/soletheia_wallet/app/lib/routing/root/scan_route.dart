part of '../router.dart';

class ScanRoute extends GoRouteData with $ScanRoute {
  const ScanRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const ScanView();
  }
}
