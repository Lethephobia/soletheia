part of '../router.dart';

class PrivateKeyWalletAccountListRoute extends RelativeGoRouteData
    with $PrivateKeyWalletAccountListRoute {
  const PrivateKeyWalletAccountListRoute();

  @override
  Future<String?> redirect(BuildContext context, GoRouterState state) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final repository = container.read(walletAccountRepositoryProvider);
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
    return const PrivateKeyWalletAccountListView();
  }
}

const _privateKeyWalletAccountListRoute =
    TypedRelativeGoRoute<PrivateKeyWalletAccountListRoute>(
      path: 'private-keys',
      routes: _walletAccountAdditionRoutes,
    );
