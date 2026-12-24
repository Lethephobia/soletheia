part of '../router.dart';

class TransactionLogsRoute extends RelativeGoRouteData
    with $TransactionLogsRoute {
  const TransactionLogsRoute();

  void open(BuildContext context) {
    AccountDetailRoute._openChild(context, this);
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final signature = state.pathParameters['accountSignature'];
    final position = state
        .pathParameters[signature == null ? 'position' : 'accountPosition'];
    return TransactionLogsView(
      signature: signature ?? state.pathParameters['signature']!,
      position: position?.split(',').last,
    );
  }
}

const _transactionLogsRoute = TypedRelativeGoRoute<TransactionLogsRoute>(
  path: 'logs',
  routes: [
    _clusterSwitchRoute,
    _settingsShellRoute,
    _walletAccountListShellRoute,
  ],
);
