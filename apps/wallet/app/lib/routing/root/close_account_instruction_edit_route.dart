part of '../router.dart';

class CloseAccountInstructionEditRoute extends GoRouteData
    with $CloseAccountInstructionEditRoute {
  const CloseAccountInstructionEditRoute({this.index});

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  final int? index;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return _CloseAccountInstructionEditPage(
      key: state.pageKey,
      index: index,
    );
  }
}

class _CloseAccountInstructionEditPage extends Page<void> {
  const _CloseAccountInstructionEditPage({
    required super.key,
    this.index,
    this.initialAccount,
    this.onSaved,
  });

  final int? index;
  final TokenAccountAddress? initialAccount;
  final VoidCallback? onSaved;

  @override
  Route<void> createRoute(BuildContext context) {
    return DialogRoute<void>(
      context: context,
      settings: this,
      useSafeArea: false,
      builder: (context) => CloseAccountInstructionEditView(
        index: index,
        initialAccount: initialAccount,
        onSaved: onSaved ?? () => Navigator.of(context).pop(),
      ),
    );
  }
}
