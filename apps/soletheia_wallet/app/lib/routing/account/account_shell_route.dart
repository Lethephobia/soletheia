part of '../router.dart';

@TypedStatefulShellRoute<AccountShellRoute>(
  branches: [
    TypedStatefulShellBranch<TokenBranch>(
      routes: [
        TypedGoRoute<TokenRoute>(
          path: '/tokens',
          routes: [
            _clusterSwitchRoute,
            _settingsRoute,
            _accountListShellRoute,
            _addAccountRoute,
          ],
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
    TypedStatefulShellBranch<ScanBranch>(
      routes: [
        TypedGoRoute<ScanRoute>(
          path: '/scan',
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
