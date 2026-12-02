part of '../router.dart';

class WalletAccountListRoute extends RelativeGoRouteData
    with $WalletAccountListRoute {
  const WalletAccountListRoute();

  static void open(BuildContext context, {required String? mnemonicId}) {
    final router = GoRouter.of(context);
    final list = const WalletAccountListRoute().subLocation;
    final add = const AddWalletAccountRoute().subLocation;
    final parent = router.state.uri.pathSegments.takeWhile(
      (segment) => segment != list && segment != add,
    );
    final listUri = Uri(pathSegments: ['', ...parent, list]);
    final group = mnemonicId == null
        ? const PrivateKeyWalletAccountListRoute().subLocation
        : MnemonicWalletAccountListRoute(mnemonicId: mnemonicId).subLocation;
    router.go('$listUri/$group');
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
    final index = segments.indexOf(const WalletAccountListRoute().subLocation);
    if (index > 0) {
      router.go(Uri(pathSegments: ['', ...segments.take(index)]).toString());
    } else {
      const TokenListRoute().go(context);
    }
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    if (PaneBreakpoint.of(context).isAtLeast(Bp.expanded)) {
      return const DetailPanePlaceholder();
    }
    return const WalletAccountListView();
  }
}

const _walletAccountAdditionRoutes = [
  _mnemonicWalletAccountCreationRoute,
  _mnemonicWalletAccountImportRoute,
  _privateKeyWalletAccountImportRoute,
];

const _walletAccountListRoute = TypedRelativeGoRoute<WalletAccountListRoute>(
  path: 'accounts',
  routes: [
    ..._walletAccountAdditionRoutes,
    _mnemonicWalletAccountListRoute,
    _privateKeyWalletAccountListRoute,
  ],
);
