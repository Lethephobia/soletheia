part of '../router.dart';

class ProgramIdlReferenceRoute extends RelativeGoRouteData
    with $ProgramIdlReferenceRoute {
  const ProgramIdlReferenceRoute();

  static String programIdOf(GoRouterState state) {
    return state.pathParameters['addressPath']?.split(',').last ??
        state.uri.queryParameters['programId'] ??
        '';
  }

  static void openInstruction(
    BuildContext context,
    AccountAddress programId,
    String name,
  ) {
    final router = GoRouter.of(context);
    final entry = ProgramIdlEntryRoute(
      category: ProgramIdlCategory.instructions,
      entry: name,
    );
    final uri = Uri.parse(
      '${router.state.uri.path}/${const ProgramIdlReferenceRoute().subLocation}/${entry.subLocation}',
    );
    router.go(
      uri
          .replace(queryParameters: {'programId': programId.toBase58()})
          .toString(),
    );
  }

  // Overview and definitions are siblings, even when a nested type is open.
  static void _openDetail(BuildContext context, RelativeGoRouteData detail) {
    final router = GoRouter.of(context);
    final segments = router.state.uri.pathSegments;
    final root = segments.indexOf(const ProgramIdlReferenceRoute().subLocation);
    final base = Uri(pathSegments: ['', ...segments.take(root + 1)]);
    final target = Uri.parse('$base/${detail.subLocation}');
    final programId = router.state.uri.queryParameters['programId'];
    router.go(
      target
          .replace(
            queryParameters: {
              ...target.queryParametersAll,
              if (programId != null) 'programId': [programId],
            },
          )
          .toString(),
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
          routes: [_programIdlJsonRoute],
        ),
        TypedRelativeGoRoute<ProgramIdlEntryRoute>(
          path: ':category/:entry',
          routes: [_programIdlJsonRoute],
        ),
      ],
    );
