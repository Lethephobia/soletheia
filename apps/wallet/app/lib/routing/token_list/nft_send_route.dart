part of '../router.dart';

class NftSendRoute extends GoRouteData with $NftSendRoute {
  const NftSendRoute({required this.assetId, this.index});

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  final String assetId;
  final int? index;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return _NftSendPage(key: state.pageKey, assetId: assetId, index: index);
  }
}

class _NftSendPage extends Page<void> {
  const _NftSendPage({required super.key, required this.assetId, this.index});

  final String assetId;
  final int? index;

  @override
  Route<void> createRoute(BuildContext context) {
    return DialogRoute<void>(
      context: context,
      settings: this,
      useSafeArea: false,
      builder: (context) => NftSendView(
        assetId: assetId,
        index: index,
        onSaved: () {
          if (index == null) {
            const TransactionCreationRoute().pushReplacement(context);
          } else {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }
}
