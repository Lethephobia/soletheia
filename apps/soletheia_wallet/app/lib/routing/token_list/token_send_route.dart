part of '../router.dart';

class TokenSendRoute extends GoRouteData with $TokenSendRoute {
  const TokenSendRoute({this.mint});

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  final String? mint;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    void onSaved() {
      const TransactionCreationRoute().pushReplacement(context);
    }

    final address = mint;
    if (address == null) {
      return _TransferSolInstructionEditPage(
        key: state.pageKey,
        onSaved: onSaved,
      );
    }
    final parsed = AccountAddress.tryParse(address);
    return _TransferCheckedInstructionEditPage(
      key: state.pageKey,
      initialMint: parsed == null ? null : MintAccountAddress(parsed),
      onSaved: onSaved,
    );
  }
}
