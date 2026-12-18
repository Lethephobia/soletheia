part of '../router.dart';

class TransferSolInstructionEditRoute extends GoRouteData
    with $TransferSolInstructionEditRoute {
  const TransferSolInstructionEditRoute({this.index});

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  final int? index;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return _TransferSolInstructionEditPage(key: state.pageKey, index: index);
  }
}

class _TransferSolInstructionEditPage extends Page<void> {
  const _TransferSolInstructionEditPage({required super.key, this.index});

  final int? index;

  @override
  Route<void> createRoute(BuildContext context) {
    return DialogRoute<void>(
      context: context,
      settings: this,
      useSafeArea: false,
      builder: (_) => TransferSolInstructionEditView(index: index),
    );
  }
}
