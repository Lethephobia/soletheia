part of '../router.dart';

class ProgramIdlEntryRoute extends RelativeGoRouteData
    with $ProgramIdlEntryRoute {
  const ProgramIdlEntryRoute({
    required this.category,
    required this.entry,
    this.types = const [],
  });

  final ProgramIdlCategory category;
  final String entry;
  final List<String> types;

  // Selecting an index row replaces the current definition. Followed type
  // references stay in the URL so Back can retrace them without losing the index.
  void open(BuildContext context) {
    final router = GoRouter.of(context);
    final segments = router.state.uri.pathSegments;
    final root = segments.indexOf(const ProgramIdlReferenceRoute().subLocation);
    final base = Uri(pathSegments: ['', ...segments.take(root + 1)]);
    router.go('$base/$subLocation');
  }

  void openType(BuildContext context, String name) {
    final trail = [if (category == ProgramIdlCategory.types) entry, ...types];
    final index = trail.indexOf(name);
    final next = index < 0 ? [...trail, name] : trail.take(index + 1);
    ProgramIdlEntryRoute(
      category: category,
      entry: entry,
      types: next.skip(category == ProgramIdlCategory.types ? 1 : 0).toList(),
    ).open(context);
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final programId = ProgramIdlReferenceRoute.programIdOf(state);
    void back() {
      ProgramIdlEntryRoute(
        category: category,
        entry: entry,
        types: types.sublist(0, types.length - 1),
      ).open(context);
    }

    return NavigatorPopHandler<void>(
      enabled: types.isNotEmpty,
      onPopWithResult: (_) => back(),
      child: Navigator(
        pages: [
          MaterialPage<void>(
            key: ValueKey((category, entry)),
            child: ProgramIdlDetailView(
              programId: programId,
              route: ProgramIdlEntryRoute(category: category, entry: entry),
              leading: BackButton(onPressed: () => GoRouter.of(context).pop()),
            ),
          ),
          for (final (index, name) in types.indexed)
            MaterialPage<void>(
              key: ValueKey((index, name)),
              child: ProgramIdlDetailView(
                programId: programId,
                route: ProgramIdlEntryRoute(
                  category: category,
                  entry: entry,
                  types: types.take(index + 1).toList(),
                ),
              ),
            ),
        ],
        onDidRemovePage: (page) {
          if (types.isNotEmpty &&
              page.key == ValueKey((types.length - 1, types.last)) &&
              context.mounted &&
              GoRouter.of(context).state.uri == state.uri) {
            back();
          }
        },
      ),
    );
  }
}
