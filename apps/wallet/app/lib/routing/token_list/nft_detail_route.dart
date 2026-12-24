part of '../router.dart';

class NftDetailRoute extends GoRouteData with $NftDetailRoute {
  const NftDetailRoute({required this.assetId});

  final String assetId;

  void open(BuildContext context) {
    if (AccountTokensShell.addressOf(context) == null) {
      go(context);
      return;
    }
    AccountTokensRoute._openDetail(
      context,
      AccountNftDetailRoute(accountAssetId: assetId),
    );
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return NftDetailView(assetId: assetId);
  }
}
