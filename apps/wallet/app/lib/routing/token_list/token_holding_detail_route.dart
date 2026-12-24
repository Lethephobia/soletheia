part of '../router.dart';

class TokenHoldingDetailRoute extends GoRouteData
    with $TokenHoldingDetailRoute {
  const TokenHoldingDetailRoute({required this.mint});

  final String mint;

  void open(BuildContext context) {
    if (AccountTokensShell.addressOf(context) == null) {
      go(context);
      return;
    }
    AccountTokensRoute._openDetail(
      context,
      AccountTokenHoldingDetailRoute(accountMint: mint),
    );
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return TokenHoldingDetailView(mint: mint);
  }
}
