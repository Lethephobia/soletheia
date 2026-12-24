part of '../router.dart';

class AccountTransactionInstructionRoute extends RelativeGoRouteData
    with $AccountTransactionInstructionRoute {
  const AccountTransactionInstructionRoute({required this.accountPosition});

  final String accountPosition;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return TransactionInstructionDetailRoute(
      signature: state.pathParameters['accountSignature']!,
      position: accountPosition,
    ).build(context, state);
  }
}
