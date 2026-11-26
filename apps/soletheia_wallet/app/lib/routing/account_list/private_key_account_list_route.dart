part of '../router.dart';

class PrivateKeyAccountListRoute extends RelativeGoRouteData
    with $PrivateKeyAccountListRoute {
  const PrivateKeyAccountListRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const PrivateKeyAccountListView();
  }
}

const _privateKeyAccountListRoute =
    TypedRelativeGoRoute<PrivateKeyAccountListRoute>(
      path: 'private-keys',
      routes: _accountAdditionRoutes,
    );
