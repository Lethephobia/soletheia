part of '../router.dart';

class AddWalletAccountRoute extends RelativeGoRouteData
    with $AddWalletAccountRoute {
  const AddWalletAccountRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const OnboardingView(isAddingWalletAccount: true);
  }
}

const _addWalletAccountRoute = TypedRelativeGoRoute<AddWalletAccountRoute>(
  path: 'add-account',
  routes: [
    _mnemonicWalletAccountCreationRoute,
    _mnemonicWalletAccountImportRoute,
    _privateKeyWalletAccountImportRoute,
    _licensesRoute,
  ],
);
