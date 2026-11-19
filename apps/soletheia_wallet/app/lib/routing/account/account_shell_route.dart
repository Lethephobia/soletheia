part of '../router.dart';

@TypedStatefulShellRoute<AccountShellRoute>(
  branches: [
    TypedStatefulShellBranch<TokenBranch>(
      routes: [
        TypedGoRoute<TokenRoute>(
          path: '/tokens',
          routes: [
            _receiveRoute,
            TypedGoRoute<ScanRoute>(path: 'scan'),
            _clusterSwitchRoute,
            _settingsRoute,
            _accountListShellRoute,
            _addAccountRoute,
            TypedGoRoute<TokenDetailRoute>(
              path: 'mint/:mint',
              routes: [
                _receiveRoute,
                _clusterSwitchRoute,
                _settingsRoute,
                _accountListShellRoute,
              ],
            ),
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
