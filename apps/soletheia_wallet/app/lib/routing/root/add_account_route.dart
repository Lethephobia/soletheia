part of '../router.dart';

class AddAccountRoute extends RelativeGoRouteData with $AddAccountRoute {
  const AddAccountRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  static void complete(
    BuildContext context, {
    List<RelativeGoRouteData> destination = const [],
  }) {
    final router = GoRouter.of(context);
    final uri = router.state.uri;
    if (OnboardingRoute.contains(uri)) {
      router.refresh();
    } else if (uri.pathSegments.contains(
      const AccountListRoute().subLocation,
    )) {
      if (destination.isEmpty) {
        router.pop();
      } else {
        AccountListRoute.openChild(context, destination);
      }
    } else {
      const TokenRoute().go(context);
    }
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const OnboardingView(isAddingAccount: true);
  }
}

const _addAccountRoute = TypedRelativeGoRoute<AddAccountRoute>(
  path: 'add-account',
  routes: [
    _mnemonicAccountCreationRoute,
    _mnemonicAccountImportRoute,
    _privateKeyAccountImportRoute,
    _licensesRoute,
  ],
);
