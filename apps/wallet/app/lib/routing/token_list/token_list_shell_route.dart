part of '../router.dart';

class TokenListShellRoute extends ShellRouteData {
  const TokenListShellRoute();

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) {
    final assetId = state.pathParameters['assetId'];
    return DefaultTabController(
      length: 2,
      initialIndex: assetId == null ? 0 : 1,
      child: PaneBreakpoint.measure(
        child: TokenListLayout(
          selectedMint: state.pathParameters['mint'],
          selectedAssetId: assetId,
          navigator: navigator,
        ),
      ),
    );
  }
}

const _tokenListShellRoute = TypedShellRoute<TokenListShellRoute>(
  routes: [
    TypedGoRoute<TokenListRoute>(
      path: '/tokens',
      routes: [
        _accountDetailRoute,
        TypedGoRoute<NftDetailRoute>(
          path: 'non-fungible/:assetId',
          routes: [
            TypedGoRoute<NftSendRoute>(path: 'send'),
            _accountDetailRoute,
            _accountTransactionsShellRoute,
            _receiveRoute,
            _clusterSwitchRoute,
            _settingsShellRoute,
            _walletAccountListShellRoute,
          ],
        ),
        _receiveRoute,
        TypedGoRoute<ScanRoute>(path: 'scan'),
        TypedGoRoute<TokenSendRoute>(path: 'send'),
        TypedGoRoute<TokenBurnRoute>(path: 'burn/:mint'),
        TypedGoRoute<TokenAccountCloseRoute>(path: 'close-account'),
        _clusterSwitchRoute,
        _settingsShellRoute,
        _walletAccountListShellRoute,
        _addWalletAccountRoute,
        TypedGoRoute<TokenHoldingDetailRoute>(
          path: 'mint/:mint',
          routes: [
            _accountDetailRoute,
            _receiveRoute,
            _clusterSwitchRoute,
            _settingsShellRoute,
            _walletAccountListShellRoute,
          ],
        ),
      ],
    ),
  ],
);
