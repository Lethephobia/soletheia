import 'package:application/program.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../program.dart';
import 'program_idl_entry_title.dart';
import 'program_idl_index.dart';
import 'program_idl_recent_searches.dart';
import 'program_idl_search_group.dart';
import 'program_idl_search_tile.dart';

class ProgramIdlSearchSuggestions extends ConsumerWidget {
  const ProgramIdlSearchSuggestions({
    super.key,
    required this.programId,
    required this.query,
    required this.onSelected,
  });

  final String programId;
  final String query;
  final ValueChanged<ProgramIdlSearch> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final idl = ref.watch(
      programIdlViewModelProvider(programId).select((result) => result.value),
    );
    if (idl == null) return const SizedBox.shrink();
    final index = ProgramIdlIndex(idl);
    if (query.isEmpty) {
      return ProgramIdlRecentSearches(
        programId: programId,
        index: index,
        onSelected: onSelected,
      );
    }
    final l10n = AppLocalizations.of(context);
    final term = query.toLowerCase();
    final groups = <ProgramIdlCategory, List<ProgramIdlEntry>>{};
    for (final category in ProgramIdlCategory.values) {
      final matches = index.suggestions(category, term);
      if (matches.isNotEmpty) groups[category] = matches;
    }
    return Column(
      spacing: 2,
      children: [
        ProgramIdlSearchGroup(
          children: [
            ProgramIdlSearchTile(
              title: l10n.programIdlSearchFor(query),
              icon: Icons.search,
              onTap: () => onSelected(ProgramIdlSearch.query(query)),
            ),
          ],
        ),
        for (final group in groups.entries)
          ProgramIdlSearchGroup(
            heading: programIdlCategoryLabel(l10n, group.key),
            children: [
              for (final entry in group.value)
                ProgramIdlSearchTile(
                  title: programIdlEntryTitle(entry),
                  subtitle: index.description(entry),
                  errorCode: entry is IdlErrorEntry ? entry.value.code : null,
                  onTap: () {
                    onSelected(
                      ProgramIdlSearch.entry(entry.category, entry.id),
                    );
                  },
                ),
            ],
          ),
      ],
    );
  }
}
