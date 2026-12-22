part of '../router.dart';

class MemoInstructionEditRoute extends GoRouteData
    with $MemoInstructionEditRoute {
  const MemoInstructionEditRoute({this.index});

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  final int? index;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return _MemoInstructionEditPage(
      key: state.pageKey,
      index: index,
    );
  }
}

class _MemoInstructionEditPage extends Page<void> {
  const _MemoInstructionEditPage({required super.key, this.index});

  final int? index;

  @override
  Route<void> createRoute(BuildContext context) {
    return DialogRoute<void>(
      context: context,
      settings: this,
      useSafeArea: false,
      builder: (_) => MemoInstructionEditView(index: index),
    );
  }
}
