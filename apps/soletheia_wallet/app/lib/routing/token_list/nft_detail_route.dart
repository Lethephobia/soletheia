part of '../router.dart';

class NftDetailRoute extends GoRouteData with $NftDetailRoute {
  const NftDetailRoute({required this.assetId});

  final String assetId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return NftDetailView(assetId: assetId);
  }
}
