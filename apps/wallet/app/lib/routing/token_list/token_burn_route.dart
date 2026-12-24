part of '../router.dart';

class TokenBurnRoute extends GoRouteData with $TokenBurnRoute {
  const TokenBurnRoute({required this.mint, this.account});

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  final String mint;
  final String? account;

  @override
  String? redirect(BuildContext context, GoRouterState state) {
    if (AccountAddress.tryParse(mint) == null ||
        (account != null && AccountAddress.tryParse(account!) == null)) {
      return const TokenListRoute().location;
    }
    return null;
  }

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return _BurnCheckedInstructionEditPage(
      key: state.pageKey,
      initialMint: MintAccountAddress(AccountAddress.fromBase58(mint)),
      initialAccount: account == null
          ? null
          : TokenAccountAddress(AccountAddress.fromBase58(account!)),
      onSaved: () => const TransactionCreationRoute().pushReplacement(context),
    );
  }
}
