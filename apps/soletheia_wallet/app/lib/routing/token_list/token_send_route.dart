part of '../router.dart';

class TokenSendRoute extends GoRouteData with $TokenSendRoute {
  const TokenSendRoute({this.mint, this.source});

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  final String? mint;
  final String? source;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    void onSaved() {
      const TransactionCreationRoute().pushReplacement(context);
    }

    final address = mint;
    if (address == null && source == null) {
      return _TransferSolInstructionEditPage(
        key: state.pageKey,
        onSaved: onSaved,
      );
    }
    final parsed = AccountAddress.tryParse(address ?? '');
    final from = AccountAddress.tryParse(source ?? '');
    return _TransferCheckedInstructionEditPage(
      key: state.pageKey,
      initialMint: parsed == null || (source != null && from == null)
          ? null
          : MintAccountAddress(parsed),
      initialSource: from == null ? null : TokenAccountAddress(from),
      onSaved: onSaved,
    );
  }
}
