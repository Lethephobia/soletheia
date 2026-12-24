part of '../router.dart';

class TransactionInstructionDetailRoute extends GoRouteData
    with $TransactionInstructionDetailRoute {
  const TransactionInstructionDetailRoute({
    required this.signature,
    required this.position,
  });

  final String signature;

  // Preserve the path followed through CPI calls, including direct entry
  // from the transaction's flat execution log.
  final String position;

  void open(BuildContext context) {
    if (AccountTransactionsShell.addressOf(context) != null) {
      AccountTransactionsRoute._openDetail(
        context,
        signature,
        position: position,
      );
    } else {
      go(context);
    }
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final calls = position.split(',');
    void back() {
      TransactionInstructionDetailRoute(
        signature: signature,
        position: calls.take(calls.length - 1).join(','),
      ).open(context);
    }

    return NavigatorPopHandler<void>(
      enabled: calls.length > 1,
      onPopWithResult: (_) => back(),
      child: Navigator(
        pages: [
          for (final (index, call) in calls.indexed)
            MaterialPage<void>(
              key: ValueKey((index, call)),
              child: TransactionInstructionDetailView(
                signature: signature,
                position: calls.take(index + 1).join(','),
                leading: index == 0
                    ? BackButton(onPressed: () => GoRouter.of(context).pop())
                    : null,
              ),
            ),
        ],
        onDidRemovePage: (page) {
          if (calls.length > 1 &&
              page.key == ValueKey((calls.length - 1, calls.last)) &&
              context.mounted &&
              GoRouter.of(context).state.uri == state.uri) {
            back();
          }
        },
      ),
    );
  }
}
