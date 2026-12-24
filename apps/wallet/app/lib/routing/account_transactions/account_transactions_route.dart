part of '../router.dart';

class AccountTransactionsRoute extends RelativeGoRouteData
    with $AccountTransactionsRoute {
  const AccountTransactionsRoute();

  static void open(BuildContext context) {
    AccountDetailRoute._openCollection(
      context,
      const AccountTransactionsRoute(),
    );
  }

  static void _openDetail(
    BuildContext context,
    String signature, {
    String? position,
  }) {
    final router = GoRouter.of(context);
    final segments = router.state.uri.pathSegments;
    final root = segments.lastIndexOf(
      const AccountTransactionsRoute().subLocation,
    );
    final base = Uri(pathSegments: ['', ...segments.take(root + 1)]);
    final detail = AccountTransactionDetailRoute(accountSignature: signature);
    final location = '$base/${detail.subLocation}';
    if (position == null) {
      AccountDetailRoute._selectDetail(router, base, location);
      return;
    }
    final instruction = AccountTransactionInstructionRoute(
      accountPosition: position,
    );
    AccountDetailRoute._selectDetail(
      router,
      Uri.parse(location),
      '$location/${instruction.subLocation}',
    );
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    if (PaneBreakpoint.of(context).isAtLeast(Bp.expanded)) {
      return const DetailPanePlaceholder();
    }
    return const TransactionHistoryView();
  }
}
