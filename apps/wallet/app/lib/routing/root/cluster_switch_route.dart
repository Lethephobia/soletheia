part of '../router.dart';

class ClusterSwitchRoute extends RelativeGoRouteData with $ClusterSwitchRoute {
  const ClusterSwitchRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return _ClusterSwitchPage(key: state.pageKey);
  }
}

class _ClusterSwitchPage extends Page<void> {
  const _ClusterSwitchPage({required super.key});

  @override
  Route<void> createRoute(BuildContext context) {
    return DialogRoute<void>(
      context: context,
      settings: this,
      builder: (_) => const ClusterSwitchView(),
    );
  }
}

const _clusterSwitchRoute = TypedRelativeGoRoute<ClusterSwitchRoute>(
  path: 'switch-cluster',
);
