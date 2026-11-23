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
);
