part of '../router.dart';

class TransactionLogsRoute extends RelativeGoRouteData
    with $TransactionLogsRoute {
  const TransactionLogsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return TransactionLogsView(
      signature: state.pathParameters['signature']!,
      position: state.pathParameters['position']?.split(',').last,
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
