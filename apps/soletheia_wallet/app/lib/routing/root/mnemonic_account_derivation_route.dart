part of '../router.dart';

class MnemonicAccountDerivationRoute extends RelativeGoRouteData
    with $MnemonicAccountDerivationRoute {
  const MnemonicAccountDerivationRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return _MnemonicAccountDerivationPage(
      mnemonicId: state.pathParameters['mnemonicId']!,
      key: state.pageKey,
      restorationId: state.pageKey.value,
    );
  }
}

class _MnemonicAccountDerivationPage extends Page<void> {
  const _MnemonicAccountDerivationPage({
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
        child: MnemonicAccountDerivationView(mnemonicId: mnemonicId),
      ),
    );
  }
}

const _mnemonicAccountDerivationRoute =
    TypedRelativeGoRoute<MnemonicAccountDerivationRoute>(path: 'add');
