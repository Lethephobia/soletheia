part of '../router.dart';

class ProgramIdlJsonRoute extends RelativeGoRouteData
    with $ProgramIdlJsonRoute {
  const ProgramIdlJsonRoute();

  void open(BuildContext context) {
    ProgramIdlReferenceRoute._openDetail(context, this);
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ProgramIdlJsonView(
      programId: ProgramIdlReferenceRoute.programIdOf(state),
    );
  }
}

const _programIdlJsonRoute = TypedRelativeGoRoute<ProgramIdlJsonRoute>(
  path: 'json',
);
