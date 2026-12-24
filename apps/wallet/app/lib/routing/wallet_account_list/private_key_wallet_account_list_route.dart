part of '../router.dart';

class PrivateKeyWalletAccountListRoute extends RelativeGoRouteData
    with $PrivateKeyWalletAccountListRoute {
  const PrivateKeyWalletAccountListRoute();

  @override
  String? redirect(BuildContext context, GoRouterState state) {
    final container = ProviderScope.containerOf(context, listen: false);
    final accounts = container
        .read(privateKeyWalletAccountListViewModelProvider)
        .asData;
    if (accounts == null || accounts.value != null) return null;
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
