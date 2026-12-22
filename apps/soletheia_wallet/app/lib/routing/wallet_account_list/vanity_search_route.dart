part of '../router.dart';

class VanitySearchRoute extends RelativeGoRouteData with $VanitySearchRoute {
  const VanitySearchRoute();

  void open(BuildContext context) {
    WalletAccountListRoute._openDetail(context, subLocation);
  }

  @override
  String? redirect(BuildContext context, GoRouterState state) {
    final container = ProviderScope.containerOf(context, listen: false);
    final search = container
        .read(vanitySearchViewModelProvider)
        .backgroundSearch;
    if (search != null) return null;
    final path = state.matchedLocation;
    return path.substring(0, path.lastIndexOf('/'));
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const VanitySearchView();
  }
}

const _vanitySearchRoute = TypedRelativeGoRoute<VanitySearchRoute>(
  path: 'vanity-search',
  routes: _walletAccountAdditionRoutes,
);
