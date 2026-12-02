part of '../router.dart';

class MnemonicWalletAccountCreationRoute extends RelativeGoRouteData
    with $MnemonicWalletAccountCreationRoute {
  const MnemonicWalletAccountCreationRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return _MnemonicWalletAccountCreationPage(
      key: state.pageKey,
      restorationId: state.pageKey.value,
    );
  }
}

class _MnemonicWalletAccountCreationPage extends Page<void> {
  const _MnemonicWalletAccountCreationPage({
    required super.key,
    required super.restorationId,
  });

  @override
  Route<void> createRoute(BuildContext context) {
    return DialogRoute<void>(
      context: context,
      settings: this,
      useSafeArea: false,
      builder: (_) =>
          const ScaffoldMessenger(child: MnemonicWalletAccountCreationView()),
    );
  }
}

const _mnemonicWalletAccountCreationRoute =
    TypedRelativeGoRoute<MnemonicWalletAccountCreationRoute>(
      path: 'create-account',
    );
