part of '../router.dart';

class ProgramIdlReferenceRoute extends RelativeGoRouteData
    with $ProgramIdlReferenceRoute {
  const ProgramIdlReferenceRoute();

  static String programIdOf(GoRouterState state) {
    return state.pathParameters['programId'] ??
        state.pathParameters['addressPath']!.split(',').last;
  }

  // Overview and definitions are siblings, even when a nested type is open.
  static void _openDetail(BuildContext context, RelativeGoRouteData detail) {
    final router = GoRouter.of(context);
    final segments = router.state.uri.pathSegments;
    final root = segments.indexOf(const ProgramIdlReferenceRoute().subLocation);
    final base = Uri(pathSegments: ['', ...segments.take(root + 1)]);
    router.go('$base/${detail.subLocation}');
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    if (PaneBreakpoint.of(context).isAtLeast(Bp.expanded)) {
      return const DetailPanePlaceholder();
    }
    return ProgramIdlReferenceView(programId: programIdOf(state));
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
