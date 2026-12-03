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
            _receiveRoute,
            _clusterSwitchRoute,
            _settingsRoute,
            _walletAccountListShellRoute,
          ],
        ),
        _receiveRoute,
        TypedGoRoute<ScanRoute>(path: 'scan'),
        _clusterSwitchRoute,
        _settingsRoute,
        _walletAccountListShellRoute,
        _addWalletAccountRoute,
        TypedGoRoute<TokenHoldingDetailRoute>(
          path: 'mint/:mint',
          routes: [
            TypedGoRoute<TokenAccountDetailRoute>(
              path: 'token-accounts/:tokenAccountAddress',
              routes: [
                _accountDetailRoute,
                _programDetailRoute,
                _receiveRoute,
                _clusterSwitchRoute,
                _settingsRoute,
                _walletAccountListShellRoute,
              ],
            ),
            TypedGoRoute<MintDetailRoute>(
              path: 'details',
              routes: [
                TypedGoRoute<MetadataAccountDetailRoute>(
                  path: 'metadata/:metadataAddress',
                  routes: [
                    _accountDetailRoute,
                    _programDetailRoute,
                    _receiveRoute,
                    _clusterSwitchRoute,
                    _settingsRoute,
                    _walletAccountListShellRoute,
                  ],
                ),
                _accountDetailRoute,
                _programDetailRoute,
                _receiveRoute,
                _clusterSwitchRoute,
                _settingsRoute,
                _walletAccountListShellRoute,
              ],
            ),
            _receiveRoute,
            _clusterSwitchRoute,
            _settingsRoute,
            _walletAccountListShellRoute,
          ],
        ),
      ],
    ),
  ],
);
