part of '../router.dart';

class AccountTransactionDetailRoute extends RelativeGoRouteData
    with $AccountTransactionDetailRoute {
  const AccountTransactionDetailRoute({required this.accountSignature});

  final String accountSignature;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return TransactionDetailView(signature: accountSignature);
  }
}
