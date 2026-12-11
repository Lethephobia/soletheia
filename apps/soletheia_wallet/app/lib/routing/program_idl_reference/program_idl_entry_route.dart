part of '../router.dart';

class ProgramIdlEntryRoute extends RelativeGoRouteData
    with $ProgramIdlEntryRoute {
  const ProgramIdlEntryRoute({
    required this.category,
    required this.entry,
    this.account,
    this.types = const [],
  });

  final ProgramIdlCategory category;
  final String entry;
  final String? account;
  final List<String> types;

  ProgramIdlCategory get currentCategory {
    if (types.isNotEmpty) return ProgramIdlCategory.types;
    if (account != null) return ProgramIdlCategory.accounts;
    return category;
  }

  String get currentEntry => types.lastOrNull ?? account ?? entry;

  // Selecting an index row replaces the current definition. Followed
  // references stay in the URL so Back can retrace them without losing the index.
  void open(BuildContext context) {
    ProgramIdlReferenceRoute._openDetail(context, this);
  }

  void openAccount(BuildContext context, String name) {
    ProgramIdlEntryRoute(
      category: category,
      entry: entry,
      account: name,
    ).open(context);
  }

  void openType(BuildContext context, String name) {
    final trail = [if (category == ProgramIdlCategory.types) entry, ...types];
    final index = trail.indexOf(name);
    final next = index < 0 ? [...trail, name] : trail.take(index + 1);
    ProgramIdlEntryRoute(
      category: category,
      entry: entry,
      account: account,
      types: next.skip(category == ProgramIdlCategory.types ? 1 : 0).toList(),
    ).open(context);
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return _buildDetail(
      context,
      state,
      ProgramIdlReferenceRoute.programIdOf(state),
    );
  }

  Widget _buildDetail(
    BuildContext context,
    GoRouterState state,
    String programId,
  ) {
    final trail = [
      ProgramIdlEntryRoute(category: category, entry: entry),
      if (account != null)
        ProgramIdlEntryRoute(
          category: category,
          entry: entry,
          account: account,
        ),
      for (var i = 1; i <= types.length; i++)
        ProgramIdlEntryRoute(
          category: category,
          entry: entry,
          account: account,
          types: types.take(i).toList(),
        ),
    ];
    final pages = [
      for (final (index, route) in trail.indexed)
        MaterialPage<void>(
          key: ValueKey(route.subLocation),
          child: ProgramIdlDetailView(
            programId: programId,
            route: route,
            leading: index == 0
                ? BackButton(onPressed: () => GoRouter.of(context).pop())
                : null,
          ),
        ),
    ];

    void back() {
      trail[trail.length - 2].open(context);
    }

    return NavigatorPopHandler<void>(
      enabled: trail.length > 1,
      onPopWithResult: (_) => back(),
      child: Navigator(
        pages: pages,
        onDidRemovePage: (page) {
          if (trail.length > 1 &&
              page.key == pages.last.key &&
              context.mounted &&
              GoRouter.of(context).state.uri == state.uri) {
            back();
          }
        },
      ),
    );
  }
}
