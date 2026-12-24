part of '../router.dart';

// Match the last account that opens another collection. The preceding
// collection stays mounted underneath this pushed shell, even for deep links
// within its token or transaction details.
@TypedGoRoute<LinkedAccountShellRoute>(
  path:
      r'/:parent(.+/account/.+|tokens/non-fungible/[^/]+/transactions/.+)'
      r'/account/:addressPath([^/]+(?=/(tokens|transactions)))',
  routes: [
    _accountTokensShellRoute,
    _accountTransactionsShellRoute,
  ],
)
class LinkedAccountShellRoute extends GoRouteData
    with $LinkedAccountShellRoute {
  const LinkedAccountShellRoute({
    required this.parent,
    required this.addressPath,
  });

  final String parent;
  final String addressPath;

  // The parent is a path, not a single percent-encoded path segment.
  @override
  String get location =>
      '/$parent/${AccountDetailRoute(addressPath: addressPath).subLocation}';

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return AccountDetailRoute(addressPath: addressPath).build(context, state);
  }
}
