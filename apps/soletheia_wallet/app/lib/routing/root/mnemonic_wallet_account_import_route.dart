part of '../router.dart';

class MnemonicWalletAccountImportRoute extends RelativeGoRouteData
    with $MnemonicWalletAccountImportRoute {
  const MnemonicWalletAccountImportRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return _MnemonicWalletAccountImportPage(
      key: state.pageKey,
      restorationId: state.pageKey.value,
    );
  }
}

class _MnemonicWalletAccountImportPage extends Page<void> {
  const _MnemonicWalletAccountImportPage({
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
          const ScaffoldMessenger(child: MnemonicWalletAccountImportView()),
    );
  }
}

const _mnemonicWalletAccountImportRoute =
    TypedRelativeGoRoute<MnemonicWalletAccountImportRoute>(
      path: 'import-mnemonic',
    );
