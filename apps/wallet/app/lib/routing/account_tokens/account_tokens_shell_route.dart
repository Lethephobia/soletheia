part of '../router.dart';

class AccountTokensShellRoute extends ShellRouteData {
  const AccountTokensShellRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) {
    final address = state.pathParameters['addressPath']!.split(',').last;
    return AccountTokensShell(
      address: AccountAddress.fromBase58(address),
      selectedMint: state.pathParameters['accountMint'],
      selectedAssetId: state.pathParameters['accountAssetId'],
      navigator: navigator,
    );
  }
}

const _accountTokensShellRoute = TypedShellRoute<AccountTokensShellRoute>(
  routes: [
    TypedRelativeGoRoute<AccountTokensRoute>(
      path: 'tokens',
      routes: [
        TypedRelativeGoRoute<AccountTokenHoldingDetailRoute>(
          path: 'mint/:accountMint',
          routes: [
            _linkedAccountDetailRoute,
            _clusterSwitchRoute,
            _settingsShellRoute,
            _walletAccountListShellRoute,
          ],
        ),
        TypedRelativeGoRoute<AccountNftDetailRoute>(
          path: 'non-fungible/:accountAssetId',
          routes: [
            _linkedAccountDetailRoute,
            _accountTransactionsShellRoute,
            _clusterSwitchRoute,
            _settingsShellRoute,
            _walletAccountListShellRoute,
          ],
        ),
      ],
    ),
  ],
);
