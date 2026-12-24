part of '../router.dart';

class TransactionReviewRoute extends GoRouteData with $TransactionReviewRoute {
  const TransactionReviewRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  @override
  String? redirect(BuildContext context, GoRouterState state) {
    final container = ProviderScope.containerOf(context, listen: false);
    final review = container.read(transactionReviewViewModelProvider).value;
    return review == null ? const TransactionCreationRoute().location : null;
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const TransactionReviewView();
  }
}
