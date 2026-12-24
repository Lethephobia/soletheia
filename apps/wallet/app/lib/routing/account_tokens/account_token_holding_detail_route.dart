part of '../router.dart';

class AccountTokenHoldingDetailRoute extends RelativeGoRouteData
    with $AccountTokenHoldingDetailRoute {
  const AccountTokenHoldingDetailRoute({required this.accountMint});

  final String accountMint;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return TokenHoldingDetailView(mint: accountMint);
  }
}
