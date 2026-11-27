part of '../router.dart';

class TransactionHistoryRoute extends GoRouteData
    with $TransactionHistoryRoute {
  const TransactionHistoryRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const TransactionHistoryView();
  }
}
