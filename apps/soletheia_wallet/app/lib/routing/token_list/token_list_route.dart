part of '../router.dart';

class TokenListRoute extends GoRouteData with $TokenListRoute {
  const TokenListRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    if (Bp.of(context).isAtLeast(Bp.expanded)) return const TokenDetailView();
    return const TokenListView();
  }
}
