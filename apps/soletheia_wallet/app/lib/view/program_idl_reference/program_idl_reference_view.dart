import 'package:application/program.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../program.dart';
import '../../responsive.dart';
import 'program_idl_entry_tile.dart';
import 'program_idl_index_entry.dart';
import 'program_idl_reference_app_bar.dart';
import 'program_idl_reference_view_model.dart';
import 'program_idl_tab_label.dart';

class ProgramIdlReferenceView extends ConsumerStatefulWidget {
  const ProgramIdlReferenceView({
    super.key,
    required this.programId,
    this.selectedCategory,
    this.selectedEntry,
  });

  final String programId;
  final ProgramIdlCategory? selectedCategory;
  final String? selectedEntry;

  @override
  ConsumerState<ProgramIdlReferenceView> createState() {
    return _ProgramIdlReferenceViewState();
  }
}

class _ProgramIdlReferenceViewState
    extends ConsumerState<ProgramIdlReferenceView> {
  static const _headerPadding = EdgeInsets.fromLTRB(16, 8, 16, 0);
  static const _listSpacing = 12.0;
  static const _radius = Radius.circular(16);
  static const _gap = 2.0;
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(
      text: ref.read(programIdlReferenceViewModelProvider(widget.programId)),
    );
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final result = ref.watch(programIdlViewModelProvider(widget.programId));
    final l10n = AppLocalizations.of(context);
    final body = switch (result) {
      AsyncLoading() => const Center(child: CircularProgressIndicator()),
      AsyncError(value: null) => const SizedBox.shrink(),
      AsyncData(value: null) => Center(child: Text(l10n.programIdlUnavailable)),
      AsyncData(value: final idl?) ||
      AsyncError(value: final idl?) => _index(context, idl),
    };
    if (wide) return body;
    return Scaffold(
      appBar: ProgramIdlReferenceAppBar(programId: widget.programId),
      body: SafeArea(child: body),
    );
  }

  Widget _index(BuildContext context, ProgramIdl idl) {
    final l10n = AppLocalizations.of(context);
    final provider = programIdlReferenceViewModelProvider(widget.programId);
    final text = ref.watch(provider);
    final query = text.trim().toLowerCase();
    final entries = {
      for (final category in ProgramIdlCategory.values)
        category: ProgramIdlIndexEntry.entries(
          idl,
          category,
        ).where((entry) => entry.matches(query)).toList(),
    };
    final controller = DefaultTabController.of(context);
    return Column(
      children: [
        Padding(
          padding: _headerPadding,
          child: Column(
            children: [
              SearchBar(
                controller: _search,
                backgroundColor: WidgetStatePropertyAll(
                  Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                hintText: l10n.programIdlSearch,
                leading: const Icon(Icons.search),
                onChanged: ref.read(provider.notifier).search,
                trailing: [
                  if (text.isNotEmpty)
                    IconButton(
                      tooltip: l10n.programIdlClearSearch,
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _search.clear();
                        ref.read(provider.notifier).search('');
                      },
                    ),
                ],
              ),
              TabBar(
                isScrollable: true,
                tabs: [
                  for (final category in ProgramIdlCategory.values)
                    Tab(
                      child: ProgramIdlTabLabel(
                        label: category.label(l10n),
                        matchCount: query.isEmpty
                            ? null
                            : entries[category]!.length,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final category = ProgramIdlCategory.values[controller.index];
              final rows = entries[category]!;
              if (rows.isEmpty) {
                return Center(
                  child: Text(
                    query.isEmpty
                        ? l10n.programIdlEmpty
                        : l10n.programIdlNoResults,
                  ),
                );
              }
              return ListView.separated(
                key: PageStorageKey((category, query.isEmpty)),
                primary: false,
                padding: ListDetailPanes.listPadding.copyWith(
                  top: _listSpacing,
                ),
                itemCount: rows.length,
                separatorBuilder: (_, _) => const SizedBox(height: _gap),
                itemBuilder: (context, i) {
                  final entry = rows[i];
                  return ProgramIdlEntryTile(
                    category: category,
                    entry: entry,
                    selected:
                        widget.selectedCategory == category &&
                        widget.selectedEntry == entry.id,
                    borderRadius: BorderRadius.vertical(
                      top: i == 0 ? _radius : Radius.zero,
                      bottom: i == rows.length - 1 ? _radius : Radius.zero,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
