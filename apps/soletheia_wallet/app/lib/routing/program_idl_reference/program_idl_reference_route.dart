part of '../router.dart';

class ProgramIdlReferenceRoute extends RelativeGoRouteData
    with $ProgramIdlReferenceRoute {
  const ProgramIdlReferenceRoute();

  static String programIdOf(GoRouterState state) {
    return state.pathParameters['addressPath']!.split(',').last;
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final programId = programIdOf(state);
    if (PaneBreakpoint.of(context).isAtLeast(Bp.expanded)) {
      return ProgramIdlOverviewView(programId: programId);
    }
    return ProgramIdlReferenceView(programId: programId);
  }
}

const _programIdlReferenceRoute =
    TypedRelativeGoRoute<ProgramIdlReferenceRoute>(
      path: 'idl',
      routes: [
        _programIdlJsonRoute,
        TypedRelativeGoRoute<ProgramIdlOverviewRoute>(
          path: 'overview',
          routes: [_programIdlJsonRoute],
        ),
        TypedRelativeGoRoute<ProgramIdlEntryRoute>(
          path: ':category/:entry',
          routes: [_programIdlJsonRoute],
        ),
      ],
    );
