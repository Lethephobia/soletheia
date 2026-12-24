part of '../router.dart';

class AccountTokensRoute extends RelativeGoRouteData with $AccountTokensRoute {
  const AccountTokensRoute();

  static void open(BuildContext context) {
    AccountDetailRoute._openCollection(context, const AccountTokensRoute());
  }

  static void _openDetail(BuildContext context, RelativeGoRouteData detail) {
    final router = GoRouter.of(context);
    final segments = router.state.uri.pathSegments;
    final root = segments.lastIndexOf(const AccountTokensRoute().subLocation);
    final base = Uri(pathSegments: ['', ...segments.take(root + 1)]);
    AccountDetailRoute._selectDetail(
      router,
      base,
      '$base/${detail.subLocation}',
    );
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    if (PaneBreakpoint.of(context).isAtLeast(Bp.expanded)) {
      return const DetailPanePlaceholder();
    }
    return const TokenListView();
  }
}
