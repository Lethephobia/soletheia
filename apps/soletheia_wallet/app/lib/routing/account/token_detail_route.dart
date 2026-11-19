part of '../router.dart';

class TokenDetailRoute extends GoRouteData with $TokenDetailRoute {
  const TokenDetailRoute({required this.mint});

  final String mint;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return TokenView(selectedMint: mint);
  }
}
