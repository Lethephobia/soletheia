part of '../router.dart';

class MplCoreTransferV1InstructionEditRoute extends GoRouteData
    with $MplCoreTransferV1InstructionEditRoute {
  const MplCoreTransferV1InstructionEditRoute({this.index});

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  final int? index;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return _MplCoreTransferV1InstructionEditPage(
      key: state.pageKey,
      index: index,
    );
  }
}

class _MplCoreTransferV1InstructionEditPage extends Page<void> {
  const _MplCoreTransferV1InstructionEditPage({required super.key, this.index});

  final int? index;

  @override
  Route<void> createRoute(BuildContext context) {
    return DialogRoute<void>(
      context: context,
      settings: this,
      useSafeArea: false,
      builder: (context) => MplCoreTransferV1InstructionEditView(
        index: index,
        onSaved: () => Navigator.of(context).pop(),
      ),
    );
  }
}
