part of '../router.dart';

class TransactionHistoryRoute extends GoRouteData
    with $TransactionHistoryRoute {
  const TransactionHistoryRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    if (PaneBreakpoint.of(context).isAtLeast(Bp.expanded)) {
      return const DetailPanePlaceholder();
    }
    return const TransactionHistoryView();
  }
}
