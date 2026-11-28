part of '../router.dart';

class TokenListShellRoute extends ShellRouteData {
  const TokenListShellRoute();

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) {
    final sample = SampleNft.values.asNameMap()[state.pathParameters['sample']];
    return DefaultTabController(
      length: 2,
      initialIndex: sample == null ? 0 : 1,
      child: PaneBreakpoint.measure(
        child: TokenListLayout(
          selectedMint: state.pathParameters['mint'],
          selectedSample: sample,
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
        TypedGoRoute<SampleNftDetailRoute>(
          path: 'non-fungible/sample/:sample',
          routes: [
            _receiveRoute,
            _clusterSwitchRoute,
            _settingsRoute,
            _accountListShellRoute,
          ],
        ),
        _receiveRoute,
        TypedGoRoute<ScanRoute>(path: 'scan'),
        _clusterSwitchRoute,
        _settingsRoute,
        _accountListShellRoute,
        _addAccountRoute,
        TypedGoRoute<TokenHoldingDetailRoute>(
          path: 'mint/:mint',
          routes: [
            TypedGoRoute<TokenAccountDetailRoute>(
              path: 'token-accounts/:tokenAccountAddress',
              routes: [
                _programDetailRoute,
                _receiveRoute,
                _clusterSwitchRoute,
                _settingsRoute,
                _accountListShellRoute,
              ],
            ),
            TypedGoRoute<MintDetailRoute>(
              path: 'details',
              routes: [
                TypedGoRoute<MetadataAccountDetailRoute>(
                  path: 'metadata/:metadataAddress',
                  routes: [
                    _programDetailRoute,
                    _receiveRoute,
                    _clusterSwitchRoute,
                    _settingsRoute,
                    _accountListShellRoute,
                  ],
                ),
                _programDetailRoute,
                _receiveRoute,
                _clusterSwitchRoute,
                _settingsRoute,
                _accountListShellRoute,
              ],
            ),
            _receiveRoute,
            _clusterSwitchRoute,
            _settingsRoute,
            _accountListShellRoute,
          ],
        ),
      ],
    ),
  ],
);
