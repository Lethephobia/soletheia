part of '../router.dart';

class ProgramIdlDetailRoute extends RelativeGoRouteData
    with $ProgramIdlDetailRoute {
  const ProgramIdlDetailRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final programId = state.pathParameters['addressPath']!.split(',').last;
    return ProgramIdlDetailView(programId: programId);
  }
}

const _programIdlDetailRoute = TypedRelativeGoRoute<ProgramIdlDetailRoute>(
  path: 'idl',
  routes: [
    _receiveRoute,
    _clusterSwitchRoute,
    _settingsRoute,
    _walletAccountListShellRoute,
  ],
);
