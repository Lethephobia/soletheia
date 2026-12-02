part of '../router.dart';

@TypedStatefulShellRoute<WalletAccountShellRoute>(
  branches: [
    TypedStatefulShellBranch<TokenBranch>(routes: [_tokenListShellRoute]),
    TypedStatefulShellBranch<TransactionHistoryBranch>(
      routes: [_transactionHistoryShellRoute],
    ),
    TypedStatefulShellBranch<TradeBranch>(
      routes: [
        TypedGoRoute<TradeRoute>(
          path: '/trade',
          routes: [
            _clusterSwitchRoute,
            _settingsRoute,
            _walletAccountListShellRoute,
          ],
        ),
      ],
    ),
  ],
)
class WalletAccountShellRoute extends StatefulShellRouteData {
  const WalletAccountShellRoute();
  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) {
    return WalletAccountShell(navigationShell: navigationShell);
  }
}
