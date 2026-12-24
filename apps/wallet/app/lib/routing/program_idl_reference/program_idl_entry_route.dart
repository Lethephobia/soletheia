part of '../router.dart';

class ProgramIdlEntryRoute extends RelativeGoRouteData
    with $ProgramIdlEntryRoute {
  const ProgramIdlEntryRoute({
    required this.category,
    required this.entry,
    this.parents = const [],
    this.account,
    this.types = const [],
  });

  factory ProgramIdlEntryRoute.fromId(
    ProgramIdlCategory category,
    ProgramIdlEntryId id,
  ) {
    if (category == ProgramIdlCategory.instructions) {
      final path = id.instructionPath;
      return ProgramIdlEntryRoute(
        category: category,
        entry: path.last,
        parents: path.sublist(0, path.length - 1),
      );
    }
    return ProgramIdlEntryRoute(category: category, entry: id.value);
  }

  final ProgramIdlCategory category;
  final String entry;
  final List<String> parents;
  final String? account;
  final List<String> types;

  ProgramIdlEntryId get id {
    if (category == ProgramIdlCategory.instructions) {
      return ProgramIdlEntryId.fromInstructionPath([...parents, entry]);
    }
    return ProgramIdlEntryId(entry);
  }

  ProgramIdlCategory get currentCategory {
    if (types.isNotEmpty) return ProgramIdlCategory.types;
    if (account != null) return ProgramIdlCategory.accounts;
    return category;
  }

  ProgramIdlEntryId get currentId {
    if (types.isNotEmpty) return ProgramIdlEntryId(types.last);
    if (account case final name?) return ProgramIdlEntryId(name);
    return id;
  }

  // Selecting an index row replaces the current definition. Followed
  // references stay in the URL so Back can retrace them without losing the index.
  void open(BuildContext context) {
    ProgramIdlReferenceRoute._openDetail(context, this);
  }

  void openAccount(BuildContext context, ProgramIdlEntryId id) {
    ProgramIdlEntryRoute(
      category: category,
      entry: entry,
      parents: parents,
      account: id.value,
    ).open(context);
  }

  void openType(BuildContext context, ProgramIdlEntryId id) {
    final trail = [if (category == ProgramIdlCategory.types) entry, ...types];
    final index = trail.indexOf(id.value);
    final next = index < 0 ? [...trail, id.value] : trail.take(index + 1);
    ProgramIdlEntryRoute(
      category: category,
      entry: entry,
      parents: parents,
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
      ProgramIdlEntryRoute(category: category, entry: entry, parents: parents),
      if (account != null)
        ProgramIdlEntryRoute(
          category: category,
          entry: entry,
          parents: parents,
          account: account,
        ),
      for (var i = 1; i <= types.length; i++)
        ProgramIdlEntryRoute(
          category: category,
          entry: entry,
          parents: parents,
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
