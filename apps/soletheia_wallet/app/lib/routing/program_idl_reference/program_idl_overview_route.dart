part of '../router.dart';

class ProgramIdlOverviewRoute extends RelativeGoRouteData
    with $ProgramIdlOverviewRoute {
  const ProgramIdlOverviewRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ProgramIdlOverviewView(
      programId: ProgramIdlReferenceRoute.programIdOf(state),
    );
  }
}
