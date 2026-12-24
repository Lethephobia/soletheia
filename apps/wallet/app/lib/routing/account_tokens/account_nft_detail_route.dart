part of '../router.dart';

class AccountNftDetailRoute extends RelativeGoRouteData
    with $AccountNftDetailRoute {
  const AccountNftDetailRoute({required this.accountAssetId});

  final String accountAssetId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return NftDetailView(assetId: accountAssetId);
  }
}
