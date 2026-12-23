part of '../router.dart';

class TransactionDetailRoute extends GoRouteData with $TransactionDetailRoute {
  const TransactionDetailRoute({required this.signature});

  final String signature;

  void open(BuildContext context) {
    if (AccountTransactionsShell.addressOf(context) != null) {
      AccountTransactionsRoute._openDetail(context, signature);
    } else {
      go(context);
    }
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return TransactionDetailView(signature: signature);
  }
}
