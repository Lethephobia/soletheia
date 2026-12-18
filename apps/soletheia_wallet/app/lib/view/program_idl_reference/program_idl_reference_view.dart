import 'package:application/program.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../program.dart';
import '../../responsive.dart';
import 'program_idl_entry_tile.dart';
import 'program_idl_index.dart';
import 'program_idl_reference_app_bar.dart';
import 'program_idl_reference_card.dart';
import 'program_idl_reference_view_model.dart';
import 'program_idl_search_bar.dart';
import 'program_idl_tab_label.dart';

class ProgramIdlReferenceView extends ConsumerWidget {
  const ProgramIdlReferenceView({
    super.key,
    required this.programId,
    this.selectedCategory,
    this.selectedEntry,
  });

  final String programId;
  final ProgramIdlCategory? selectedCategory;
  final ProgramIdlEntryId? selectedEntry;

  static const _listSpacing = 12.0;
  static const _radius = Radius.circular(16);
  static const _gap = 2.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final result = ref.watch(programIdlViewModelProvider(programId));
    final l10n = AppLocalizations.of(context);
    final body = switch (result) {
      AsyncLoading() => const Center(child: CircularProgressIndicator()),
      AsyncError(value: null) => const SizedBox.shrink(),
      AsyncData(value: null) => Center(child: Text(l10n.programIdlUnavailable)),
      AsyncData(value: final idl?) ||
      AsyncError(value: final idl?) => _index(context, ref, idl),
    };
    if (wide) return body;
    return Scaffold(
      appBar: const ProgramIdlReferenceAppBar(),
      body: SafeArea(child: body),
    );
  }

  Widget _index(BuildContext context, WidgetRef ref, ProgramIdl idl) {
    final l10n = AppLocalizations.of(context);
    final provider = programIdlReferenceViewModelProvider(programId);
    final text = ref.watch(provider);
    final query = text.trim().toLowerCase();
    final index = ProgramIdlIndex(idl);
    final entries = {
      for (final category in ProgramIdlCategory.values)
        category: idl
            .entries(category)
            .where((entry) => index.matches(entry, query))
            .toList(),
    };
    final selectedId = switch ((selectedCategory, selectedEntry)) {
      (final category?, final id?) => idl.findEntry(category, id)?.id,
      _ => null,
    };
    final controller = DefaultTabController.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final category = ProgramIdlCategory.values[controller.index];
        final rows = entries[category]!;
        return CustomScrollView(
          key: PageStorageKey((category, query.isEmpty)),
          primary: false,
          slivers: [
            SliverPadding(
              padding: ListDetailPanes.listPadding.copyWith(
                top: 8,
                bottom: _listSpacing,
              ),
              sliver: SliverToBoxAdapter(
                child: ProgramIdlReferenceCard(programId: programId),
              ),
            ),
            PinnedHeaderSliver(
              child: Material(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: Padding(
                  padding: ListDetailPanes.listPadding.copyWith(bottom: 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ProgramIdlSearchBar(programId: programId),
                      TabBar(
                        isScrollable: true,
                        tabs: [
                          for (final category in ProgramIdlCategory.values)
                            Tab(
                              child: ProgramIdlTabLabel(
                                label: programIdlCategoryLabel(l10n, category),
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
              ),
            ),
            if (rows.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(
                    query.isEmpty
                        ? l10n.programIdlEmpty
                        : l10n.programIdlNoResults,
                  ),
                ),
              )
            else
              SliverPadding(
                padding: ListDetailPanes.listPadding.copyWith(
                  top: _listSpacing,
                ),
                sliver: SliverList.separated(
                  itemCount: rows.length,
                  separatorBuilder: (_, _) => const SizedBox(height: _gap),
                  itemBuilder: (context, i) {
                    final entry = rows[i];
                    return ProgramIdlEntryTile(
                      entry: entry,
                      description: index.description(entry),
                      selected:
                          selectedCategory == category &&
                          selectedId == entry.id,
                      borderRadius: BorderRadius.vertical(
                        top: i == 0 ? _radius : Radius.zero,
                        bottom: i == rows.length - 1 ? _radius : Radius.zero,
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
