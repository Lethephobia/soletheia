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
            _settingsShellRoute,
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
  Page<void> pageBuilder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) {
    // Replace the branch tree in place without animating the previous wallet.
    return MaterialPage<void>(
      key: const ValueKey(WalletAccountShellRoute),
      child: WalletAccountShell(
        key: state.pageKey,
        navigationShell: navigationShell,
      ),
    );
  }
}
