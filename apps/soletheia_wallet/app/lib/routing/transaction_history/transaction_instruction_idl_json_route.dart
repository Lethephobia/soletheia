part of '../router.dart';

class TransactionInstructionIdlJsonRoute extends RelativeGoRouteData
    with $TransactionInstructionIdlJsonRoute {
  const TransactionInstructionIdlJsonRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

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
