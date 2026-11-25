part of '../router.dart';

class TokenHoldingDetailRoute extends GoRouteData
    with $TokenHoldingDetailRoute {
  const TokenHoldingDetailRoute({required this.mint});

  final String mint;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return TokenHoldingDetailView(mint: mint);
  }
}
