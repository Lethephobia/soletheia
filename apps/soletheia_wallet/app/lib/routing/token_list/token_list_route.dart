part of '../router.dart';

class TokenListRoute extends GoRouteData with $TokenListRoute {
  const TokenListRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    if (PaneBreakpoint.of(context).isAtLeast(Bp.expanded)) {
      return Center(
        child: Text(AppLocalizations.of(context).tokenListSelectPrompt),
      );
    }
    return const TokenListView();
  }
}
