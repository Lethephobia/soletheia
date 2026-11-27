part of '../router.dart';

@TypedStatefulShellRoute<AccountShellRoute>(
  branches: [
    TypedStatefulShellBranch<TokenBranch>(routes: [_tokenListShellRoute]),
    TypedStatefulShellBranch<TransactionHistoryBranch>(
      routes: [
        TypedGoRoute<TransactionHistoryRoute>(
          path: '/transactions',
          routes: [_clusterSwitchRoute, _settingsRoute, _accountListShellRoute],
        ),
      ],
    ),
    TypedStatefulShellBranch<TradeBranch>(
      routes: [
        TypedGoRoute<TradeRoute>(
          path: '/trade',
          routes: [_clusterSwitchRoute, _settingsRoute, _accountListShellRoute],
        ),
      ],
    ),
  ],
)
class AccountShellRoute extends StatefulShellRouteData {
  const AccountShellRoute();
  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) {
    return AccountShell(navigationShell: navigationShell);
  }
}
