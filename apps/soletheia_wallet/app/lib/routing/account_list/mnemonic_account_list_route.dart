part of '../router.dart';

class MnemonicAccountListRoute extends RelativeGoRouteData
    with $MnemonicAccountListRoute {
  const MnemonicAccountListRoute({required this.mnemonicId});

  final String mnemonicId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return MnemonicAccountListView(mnemonicId: mnemonicId);
  }
}

const _mnemonicAccountListRoute =
    TypedRelativeGoRoute<MnemonicAccountListRoute>(
      path: 'mnemonics/:mnemonicId',
      routes: [..._accountAdditionRoutes, _mnemonicAccountDerivationRoute, _accountDetailRoute],
    );
