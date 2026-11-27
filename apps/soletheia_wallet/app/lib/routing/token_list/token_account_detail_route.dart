part of '../router.dart';

class TokenAccountDetailRoute extends GoRouteData
    with $TokenAccountDetailRoute {
  const TokenAccountDetailRoute({
    required this.mint,
    required this.tokenAccountAddress,
  });

  final String mint;
  final String tokenAccountAddress;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return TokenAccountDetailView(
      mint: mint,
      tokenAccountAddress: tokenAccountAddress,
    );
  }
}
