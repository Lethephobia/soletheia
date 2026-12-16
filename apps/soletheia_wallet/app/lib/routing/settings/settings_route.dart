part of '../router.dart';

class SettingsRoute extends RelativeGoRouteData with $SettingsRoute {
  const SettingsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    if (PaneBreakpoint.of(context).isAtLeast(Bp.expanded)) {
      return const DetailPanePlaceholder();
    }
    return const SettingsView();
  }
}

const _settingsRoute = TypedRelativeGoRoute<SettingsRoute>(
  path: 'settings',
  routes: [_rpcEndpointsRoute, _licensesRoute],
);
