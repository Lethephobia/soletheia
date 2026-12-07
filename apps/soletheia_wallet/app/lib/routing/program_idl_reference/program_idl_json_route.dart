part of '../router.dart';

class ProgramIdlJsonRoute extends RelativeGoRouteData
    with $ProgramIdlJsonRoute {
  const ProgramIdlJsonRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  static void open(BuildContext context) {
    final router = GoRouter.of(context);
    final uri = router.state.uri;
    router.go(
      uri
          .replace(
            pathSegments: [
              '',
              ...uri.pathSegments,
              const ProgramIdlJsonRoute().subLocation,
            ],
          )
          .toString(),
    );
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
