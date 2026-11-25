part of '../router.dart';

class MintDetailRoute extends GoRouteData with $MintDetailRoute {
  const MintDetailRoute({required this.mint});

  final String mint;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return MintDetailView(mint: mint);
  }
}
