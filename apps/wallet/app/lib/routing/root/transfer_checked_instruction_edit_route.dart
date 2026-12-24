part of '../router.dart';

class TransferCheckedInstructionEditRoute extends GoRouteData
    with $TransferCheckedInstructionEditRoute {
  const TransferCheckedInstructionEditRoute({this.index});

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  final int? index;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return _TransferCheckedInstructionEditPage(
      key: state.pageKey,
      index: index,
    );
  }
}

class _TransferCheckedInstructionEditPage extends Page<void> {
  const _TransferCheckedInstructionEditPage({
    required super.key,
    this.index,
    this.initialMint,
    this.initialSource,
    this.onSaved,
  });

  final int? index;
  final MintAccountAddress? initialMint;
  final TokenAccountAddress? initialSource;
  final VoidCallback? onSaved;

  @override
  Route<void> createRoute(BuildContext context) {
    return DialogRoute<void>(
      context: context,
      settings: this,
      useSafeArea: false,
      builder: (context) => TransferCheckedInstructionEditView(
        index: index,
        initialMint: initialMint,
        initialSource: initialSource,
        onSaved: onSaved ?? () => Navigator.of(context).pop(),
      ),
    );
  }
}
