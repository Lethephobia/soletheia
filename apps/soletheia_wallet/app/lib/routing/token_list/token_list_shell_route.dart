part of '../router.dart';

class TokenListShellRoute extends ShellRouteData {
  const TokenListShellRoute();

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) {
    return PaneBreakpoint.measure(
      child: TokenListLayout(
        list: TokenListView(selectedMint: state.pathParameters['mint']),
        navigator: navigator,
      ),
    );
  }
}

const _tokenListShellRoute = TypedShellRoute<TokenListShellRoute>(
  routes: [
    TypedGoRoute<TokenListRoute>(
      path: '/tokens',
      routes: [
        _receiveRoute,
        TypedGoRoute<ScanRoute>(path: 'scan'),
        _clusterSwitchRoute,
        _settingsRoute,
        _accountListShellRoute,
        _addAccountRoute,
        TypedGoRoute<TokenHoldingDetailRoute>(
          path: 'mint/:mint',
          routes: [
            TypedGoRoute<MintDetailRoute>(
              path: 'details',
              routes: [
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
