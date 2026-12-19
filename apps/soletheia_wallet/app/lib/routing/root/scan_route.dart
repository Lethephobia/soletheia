part of '../router.dart';

class ScanRoute extends GoRouteData with $ScanRoute {
  const ScanRoute({this.addressOnly = false});

  final bool addressOnly;

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ScanView(addressOnly: addressOnly);
  }
}
