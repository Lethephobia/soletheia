part of '../router.dart';

class MnemonicWalletAccountListRoute extends RelativeGoRouteData
    with $MnemonicWalletAccountListRoute {
  const MnemonicWalletAccountListRoute({required this.mnemonicId});

  final String mnemonicId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return MnemonicWalletAccountListView(mnemonicId: mnemonicId);
  }
}

const _mnemonicWalletAccountListRoute =
    TypedRelativeGoRoute<MnemonicWalletAccountListRoute>(
      path: 'mnemonics/:mnemonicId',
      routes: [
        ..._walletAccountAdditionRoutes,
        _mnemonicWalletAccountDerivationRoute,
      ],
    );
