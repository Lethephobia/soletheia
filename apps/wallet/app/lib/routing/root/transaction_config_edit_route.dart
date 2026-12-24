part of '../router.dart';

class TransactionConfigEditRoute extends GoRouteData
    with $TransactionConfigEditRoute {
  const TransactionConfigEditRoute({required this.field});

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  final TransactionConfigField field;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return _TransactionConfigEditPage(key: state.pageKey, field: field);
  }
}

class _TransactionConfigEditPage extends Page<void> {
  const _TransactionConfigEditPage({required super.key, required this.field});

  final TransactionConfigField field;

  @override
  Route<void> createRoute(BuildContext context) {
    return DialogRoute<void>(
      context: context,
      settings: this,
      builder: (_) {
        return switch (field) {
          TransactionConfigField.computeUnitLimit =>
            const ComputeUnitLimitEditView(),
          TransactionConfigField.loadedAccountsDataSizeLimit =>
            const LoadedAccountsDataSizeLimitEditView(),
          TransactionConfigField.priorityFee => const PriorityFeeEditView(),
          TransactionConfigField.heapSize => const HeapSizeEditView(),
        };
      },
    );
  }
}
