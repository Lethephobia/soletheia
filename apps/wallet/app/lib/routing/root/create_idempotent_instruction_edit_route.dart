part of '../router.dart';

class CreateIdempotentInstructionEditRoute extends GoRouteData
    with $CreateIdempotentInstructionEditRoute {
  const CreateIdempotentInstructionEditRoute({this.index});

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  final int? index;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return _CreateIdempotentInstructionEditPage(
      key: state.pageKey,
      index: index,
    );
  }
}

class _CreateIdempotentInstructionEditPage extends Page<void> {
  const _CreateIdempotentInstructionEditPage({required super.key, this.index});

  final int? index;

  @override
  Route<void> createRoute(BuildContext context) {
    return DialogRoute<void>(
      context: context,
      settings: this,
      useSafeArea: false,
      builder: (_) => CreateIdempotentInstructionEditView(index: index),
    );
  }
}
