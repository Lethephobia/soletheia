part of '../router.dart';

class AccountListRoute extends RelativeGoRouteData with $AccountListRoute {
  const AccountListRoute();

  static void openChild(
    BuildContext context,
    List<RelativeGoRouteData> routes,
  ) {
    final router = GoRouter.of(context);
    final segments = router.state.uri.pathSegments;
    final listIndex = segments.lastIndexOf(
      const AccountListRoute().subLocation,
    );
    final listUri = Uri(
      pathSegments: ['', ...segments.take(listIndex + 1), ''],
    );
    router.go(
      listUri
          .resolve(routes.map((route) => route.subLocation).join('/'))
          .toString(),
    );
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    if (Bp.of(context).isAtLeast(Bp.expanded)) {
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
  routes: [
    ..._accountAdditionRoutes,
    _mnemonicAccountListRoute,
    _accountDetailRoute,
  ],
);
