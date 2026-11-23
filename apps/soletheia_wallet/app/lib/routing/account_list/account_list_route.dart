part of '../router.dart';

class AccountListRoute extends RelativeGoRouteData with $AccountListRoute {
  const AccountListRoute();

  static void open(BuildContext context, {String? mnemonicId}) {
    final router = GoRouter.of(context);
    final list = const AccountListRoute().subLocation;
    final add = const AddAccountRoute().subLocation;
    final parent = router.state.uri.pathSegments.takeWhile(
      (segment) => segment != list && segment != add,
    );
    final listUri = Uri(pathSegments: ['', ...parent, list]);
    if (mnemonicId == null) {
      router.go(listUri.toString());
    } else {
      final route = MnemonicAccountListRoute(mnemonicId: mnemonicId);
      router.go('$listUri/${route.subLocation}');
    }
  }

  static void afterAddition(BuildContext context, {String? mnemonicId}) {
    if (OnboardingRoute.contains(GoRouterState.of(context).uri)) {
      const TokenListRoute().go(context);
    } else {
      open(context, mnemonicId: mnemonicId);
    }
  }

  static void returnToShell(BuildContext context) {
    final router = GoRouter.of(context);
    final segments = router.state.uri.pathSegments;
    final index = segments.indexOf(const AccountListRoute().subLocation);
    if (index > 0) {
      router.go(Uri(pathSegments: ['', ...segments.take(index)]).toString());
    } else {
      const TokenListRoute().go(context);
    }
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    if (PaneBreakpoint.of(context).isAtLeast(Bp.expanded)) {
      return Center(
        child: Text(AppLocalizations.of(context).accountListSelectPrompt),
      );
    }
    return const AccountListView();
  }
}

const _accountAdditionRoutes = [
  _mnemonicAccountCreationRoute,
  _mnemonicAccountImportRoute,
  _privateKeyAccountImportRoute,
];

const _accountListRoute = TypedRelativeGoRoute<AccountListRoute>(
  path: 'accounts',
  routes: [..._accountAdditionRoutes, _mnemonicAccountListRoute],
);
