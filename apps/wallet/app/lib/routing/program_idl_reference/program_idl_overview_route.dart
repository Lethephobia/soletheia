part of '../router.dart';

class ProgramIdlOverviewRoute extends RelativeGoRouteData
    with $ProgramIdlOverviewRoute {
  const ProgramIdlOverviewRoute();

  void open(BuildContext context) {
    ProgramIdlReferenceRoute._openDetail(context, this);
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ProgramIdlOverviewView(
      programId: ProgramIdlReferenceRoute.programIdOf(state),
    );
  }
}
