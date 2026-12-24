part of '../router.dart';

class TokenAccountCloseRoute extends GoRouteData with $TokenAccountCloseRoute {
  const TokenAccountCloseRoute({this.account = ''});

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  final String account;

  @override
  String? redirect(BuildContext context, GoRouterState state) {
    return AccountAddress.tryParse(account) == null
        ? const TokenListRoute().location
        : null;
  }

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return _CloseAccountInstructionEditPage(
      key: state.pageKey,
      initialAccount: TokenAccountAddress(AccountAddress.fromBase58(account)),
      onSaved: () => const TransactionCreationRoute().pushReplacement(context),
    );
  }
}
