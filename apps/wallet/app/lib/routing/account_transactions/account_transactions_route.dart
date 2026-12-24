part of '../router.dart';

class AccountTransactionsRoute extends RelativeGoRouteData
    with $AccountTransactionsRoute {
  const AccountTransactionsRoute();

  static void open(BuildContext context) {
    const route = AccountTransactionsRoute();
    final state = GoRouterState.of(context);
    final linked = state.pathParameters['linkedAddressPath'];
    if (linked == null) {
      route.goRelative(context);
      return;
    }
    // Rebase the account chain when following a second history. This keeps
    // the route tree finite and Back still opens the account being inspected.
    final addresses = state.pathParameters['addressPath']!;
    final segments = state.uri.pathSegments;
    final root = segments.lastIndexOf(route.subLocation);
    final history = Uri(
      pathSegments: [
        '',
        ...segments.take(root - 1),
        '$addresses,$linked',
        route.subLocation,
      ],
    );
    GoRouter.of(context).go(history.toString());
  }

  static void _openDetail(
    BuildContext context,
    String signature, {
    String? position,
  }) {
    final router = GoRouter.of(context);
    final segments = router.state.uri.pathSegments;
    final root = segments.indexOf(
      const AccountTransactionsRoute().subLocation,
      1,
    );
    final base = Uri(pathSegments: ['', ...segments.take(root + 1)]);
    final detail = AccountTransactionDetailRoute(accountSignature: signature);
    final location = '$base/${detail.subLocation}';
    if (position == null) {
      router.go(location);
      return;
    }
    final instruction = AccountTransactionInstructionRoute(
      accountPosition: position,
    );
    router.go('$location/${instruction.subLocation}');
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    if (PaneBreakpoint.of(context).isAtLeast(Bp.expanded)) {
      return const DetailPanePlaceholder();
    }
    return const TransactionHistoryView();
  }
}
