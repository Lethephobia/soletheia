part of '../router.dart';

class TransactionDetailRoute extends GoRouteData with $TransactionDetailRoute {
  const TransactionDetailRoute({required this.signature});

  final String signature;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return TransactionDetailView(signature: signature);
  }
}
