part of '../router.dart';

class TransactionInstructionIdlJsonRoute extends RelativeGoRouteData
    with $TransactionInstructionIdlJsonRoute {
  const TransactionInstructionIdlJsonRoute();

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
              const TransactionInstructionIdlJsonRoute().subLocation,
            ],
          )
          .toString(),
    );
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ProgramIdlJsonView(
      programId: state.pathParameters['programId']!,
      isFullscreen: true,
    );
  }
}

const _transactionInstructionIdlJsonRoute =
    TypedRelativeGoRoute<TransactionInstructionIdlJsonRoute>(path: 'json');
