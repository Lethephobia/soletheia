part of '../router.dart';

class ProgramDetailRoute extends RelativeGoRouteData with $ProgramDetailRoute {
  const ProgramDetailRoute({required this.programId});

  final String programId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ProgramDetailView(programId: programId);
  }
}

const _programDetailRoute = TypedRelativeGoRoute<ProgramDetailRoute>(
  path: 'program/:programId',
  routes: [
    _accountDetailRoute,
    _receiveRoute,
    _clusterSwitchRoute,
    _settingsRoute,
    _walletAccountListShellRoute,
  ],
);
