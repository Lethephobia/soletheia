part of '../router.dart';

class BurnCheckedInstructionEditRoute extends GoRouteData
    with $BurnCheckedInstructionEditRoute {
  const BurnCheckedInstructionEditRoute({this.index});

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  final int? index;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return _BurnCheckedInstructionEditPage(
      key: state.pageKey,
      index: index,
    );
  }
}

class _BurnCheckedInstructionEditPage extends Page<void> {
  const _BurnCheckedInstructionEditPage({
    required super.key,
    this.index,
    this.initialMint,
    this.initialAccount,
    this.onSaved,
  });

  final int? index;
  final MintAccountAddress? initialMint;
  final TokenAccountAddress? initialAccount;
  final VoidCallback? onSaved;

  @override
  Route<void> createRoute(BuildContext context) {
    return DialogRoute<void>(
      context: context,
      settings: this,
      useSafeArea: false,
      builder: (context) => BurnCheckedInstructionEditView(
        index: index,
        initialMint: initialMint,
        initialAccount: initialAccount,
        onSaved: onSaved ?? () => Navigator.of(context).pop(),
      ),
    );
  }
}
