part of '../router.dart';

class TransactionCreationRoute extends GoRouteData
    with $TransactionCreationRoute {
  const TransactionCreationRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const ScaffoldMessenger(child: TransactionCreationView());
  }
}
