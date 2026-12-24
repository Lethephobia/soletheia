part of '../router.dart';

class PrivateKeyWalletAccountImportRoute extends RelativeGoRouteData
    with $PrivateKeyWalletAccountImportRoute {
  const PrivateKeyWalletAccountImportRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return _PrivateKeyWalletAccountImportPage(
      key: state.pageKey,
      restorationId: state.pageKey.value,
    );
  }
}

class _PrivateKeyWalletAccountImportPage extends Page<void> {
  const _PrivateKeyWalletAccountImportPage({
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
          const ScaffoldMessenger(child: PrivateKeyWalletAccountImportView()),
    );
  }
}

const _privateKeyWalletAccountImportRoute =
    TypedRelativeGoRoute<PrivateKeyWalletAccountImportRoute>(
      path: 'import-private-key',
    );
