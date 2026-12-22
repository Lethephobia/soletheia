part of '../router.dart';

class WalletAccountListShellRoute extends ShellRouteData {
  const WalletAccountListShellRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) {
    return PaneBreakpoint.measure(
      child: WalletAccountListLayout(
        navigator: navigator,
        list: WalletAccountListView(
          vanitySearchOpen: state.uri.pathSegments.contains(
            const VanitySearchRoute().subLocation,
          ),
          privateKeysOpen: state.uri.pathSegments.contains(
            const PrivateKeyWalletAccountListRoute().subLocation,
          ),
          selectedMnemonicId: state.pathParameters['mnemonicId'],
        ),
      ),
    );
  }
}

const _walletAccountListShellRoute =
    TypedShellRoute<WalletAccountListShellRoute>(
      routes: [_walletAccountListRoute],
    );
