part of '../router.dart';

class SettingsShellRoute extends ShellRouteData {
  const SettingsShellRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) {
    return PaneBreakpoint.measure(
      child: ListDetailLayout(
        title: AppLocalizations.of(context).settingsTitle,
        leading: BackButton(onPressed: () => Navigator.of(context).pop()),
        list: SettingsView(
          rpcEndpointsOpen: state.uri.pathSegments.contains(
            const RpcEndpointsRoute().subLocation,
          ),
        ),
        navigator: navigator,
      ),
    );
  }
}

const _settingsShellRoute = TypedShellRoute<SettingsShellRoute>(
  routes: [_settingsRoute],
);
