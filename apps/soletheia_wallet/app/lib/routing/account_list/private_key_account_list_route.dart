part of '../router.dart';

class PrivateKeyAccountListRoute extends RelativeGoRouteData
    with $PrivateKeyAccountListRoute {
  const PrivateKeyAccountListRoute();

  @override
  Future<String?> redirect(BuildContext context, GoRouterState state) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final repository = container.read(accountRepositoryProvider);
    try {
      final accounts = await repository.watchAll().first;
      if (accounts.any((account) => account.mnemonicDerivation == null)) {
        return null;
      }
    } on Exception {
      // The list view handles repository errors.
      return null;
    }
    final path = state.matchedLocation;
    return path.substring(0, path.lastIndexOf('/'));
  }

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
