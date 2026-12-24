part of '../router.dart';

class ProgramIdlReferenceRoute extends RelativeGoRouteData
    with $ProgramIdlReferenceRoute {
  const ProgramIdlReferenceRoute();

  void open(BuildContext context) {
    AccountDetailRoute._openChild(context, this);
  }

  static String programIdOf(GoRouterState state) {
    return state.pathParameters['programId'] ??
        (state.pathParameters['linkedAddressPath'] ??
                state.pathParameters['addressPath']!)
            .split(',')
            .last;
  }

  // Overview, JSON and definitions are siblings, even when a nested type is open.
  static void _openDetail(BuildContext context, RelativeGoRouteData detail) {
    final router = GoRouter.of(context);
    final segments = router.state.uri.pathSegments;
    final root = segments.indexOf(const ProgramIdlReferenceRoute().subLocation);
    final base = Uri(pathSegments: ['', ...segments.take(root + 1)]);
    AccountDetailRoute._selectDetail(
      router,
      base,
      '$base/${detail.subLocation}',
    );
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
        ),
        TypedRelativeGoRoute<ProgramIdlEntryRoute>(
          path: ':category/:entry',
        ),
      ],
    );
