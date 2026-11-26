part of '../router.dart';

class AccountListShellRoute extends ShellRouteData {
  const AccountListShellRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) {
    return PaneBreakpoint.measure(
      child: AccountListLayout(
        navigator: navigator,
        selectedMnemonicId: state.pathParameters['mnemonicId'],
        list: AccountListView(
          privateKeysOpen: state.uri.pathSegments.contains(
            const PrivateKeyAccountListRoute().subLocation,
          ),
          selectedMnemonicId: state.pathParameters['mnemonicId'],
        ),
      ),
    );
  }
}

const _accountListShellRoute = TypedShellRoute<AccountListShellRoute>(
  routes: [_accountListRoute],
);
