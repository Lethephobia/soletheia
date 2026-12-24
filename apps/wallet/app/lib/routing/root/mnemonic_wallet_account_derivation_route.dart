part of '../router.dart';

class MnemonicWalletAccountDerivationRoute extends RelativeGoRouteData
    with $MnemonicWalletAccountDerivationRoute {
  const MnemonicWalletAccountDerivationRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return _MnemonicWalletAccountDerivationPage(
      mnemonicId: state.pathParameters['mnemonicId']!,
      key: state.pageKey,
      restorationId: state.pageKey.value,
    );
  }
}

class _MnemonicWalletAccountDerivationPage extends Page<void> {
  const _MnemonicWalletAccountDerivationPage({
    required this.mnemonicId,
    required super.key,
    required super.restorationId,
  });

  final String mnemonicId;

  @override
  Route<void> createRoute(BuildContext context) {
    return DialogRoute<void>(
      context: context,
      settings: this,
      useSafeArea: false,
      builder: (_) => ScaffoldMessenger(
        child: MnemonicWalletAccountDerivationView(mnemonicId: mnemonicId),
      ),
    );
  }
}

const _mnemonicWalletAccountDerivationRoute =
    TypedRelativeGoRoute<MnemonicWalletAccountDerivationRoute>(path: 'add');
