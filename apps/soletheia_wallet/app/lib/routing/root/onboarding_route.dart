part of '../router.dart';

@TypedGoRoute<OnboardingRoute>(
  path: '/onboarding',
  routes: [
    _mnemonicAccountCreationRoute,
    _mnemonicAccountImportRoute,
    _privateKeyAccountImportRoute,
    _licensesRoute,
  ],
)
class OnboardingRoute extends GoRouteData with $OnboardingRoute {
  const OnboardingRoute();

  static bool contains(Uri uri) {
    final path = const OnboardingRoute().location;
    return uri.path == path || uri.path.startsWith('$path/');
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const OnboardingView();
  }
}
