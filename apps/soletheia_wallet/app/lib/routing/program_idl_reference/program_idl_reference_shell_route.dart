part of '../router.dart';

class ProgramIdlReferenceShellRoute extends ShellRouteData {
  const ProgramIdlReferenceShellRoute();

  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      _rootNavigatorKey;

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) {
    final programId = ProgramIdlReferenceRoute.programIdOf(state);
    final category = state.pathParameters['category'];
    final selected = ProgramIdlCategory.values
        .where((item) => item.name == category)
        .firstOrNull;
    final entry = state.pathParameters['entry'];
    final id = selected == null || entry == null
        ? null
        : ProgramIdlEntryRoute(
            category: selected,
            entry: entry,
            parents: state.uri.queryParametersAll['parents'] ?? const [],
          ).id;
    return PaneBreakpoint.measure(
      child: DefaultTabController(
        key: ValueKey(programId),
        length: ProgramIdlCategory.values.length,
        initialIndex: selected?.index ?? 0,
        child: ProgramIdlReferenceShell(
          programId: programId,
          category: selected,
          entry: id,
          navigator: navigator,
        ),
      ),
    );
  }
}

const _programIdlReferenceShellRoute =
    TypedShellRoute<ProgramIdlReferenceShellRoute>(
      routes: [_programIdlReferenceRoute],
    );
