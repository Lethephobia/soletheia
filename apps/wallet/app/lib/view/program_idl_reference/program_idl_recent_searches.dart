import 'package:application/program.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../program.dart';
import 'program_idl_entry_title.dart';
import 'program_idl_index.dart';
import 'program_idl_search_group.dart';
import 'program_idl_search_history_menu.dart';
import 'program_idl_search_history_view_model.dart';
import 'program_idl_search_tile.dart';

class ProgramIdlRecentSearches extends ConsumerWidget {
  const ProgramIdlRecentSearches({
    super.key,
    required this.programId,
    required this.index,
    required this.onSelected,
  });

  final String programId;
  final ProgramIdlIndex index;
  final ValueChanged<ProgramIdlSearch> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = programIdlSearchHistoryViewModelProvider(programId);
    final history = ref.watch(provider);
    final List<ProgramIdlSearch> entries;
    switch (history) {
      case AsyncData(:final value) || AsyncError(value: final value?):
        entries = value;
      case AsyncLoading() || AsyncError(retrying: true):
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: CircularProgressIndicator(
              semanticsLabel: l10n.programIdlRecentSearches,
            ),
          ),
        );
      case AsyncError():
        return const SizedBox.shrink();
    }
    final queries = <Widget>[];
    final groups = <ProgramIdlCategory, List<Widget>>{};
    for (final search in entries) {
      final List<Widget> rows;
      final String title;
      String? subtitle;
      int? errorCode;
      switch (search) {
        case ProgramIdlSearchQuery(:final text):
          rows = queries;
          title = text;
        case ProgramIdlSearchEntry(:final category, :final id):
          final entry = index.idl.findEntry(category, id);
          if (entry == null) continue;
          rows = groups[category] ??= [];
          title = programIdlEntryTitle(entry);
          subtitle = index.description(entry);
          if (entry is IdlErrorEntry) errorCode = entry.value.code;
      }
      rows.add(
        ProgramIdlSearchHistoryMenu(
          key: ValueKey(search),
          onRemove: () async {
            try {
              await ref.read(provider.notifier).remove(search);
            } on Exception {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.programIdlSearchHistoryError)),
              );
            }
          },
          child: ProgramIdlSearchTile(
            title: title,
            subtitle: subtitle,
            errorCode: errorCode,
            icon: Icons.history,
            onTap: () => onSelected(search),
          ),
        ),
      );
    }
    if (queries.isEmpty && groups.isEmpty) return const SizedBox.shrink();
    return Column(
      spacing: 2,
      children: [
        if (queries.isNotEmpty) ProgramIdlSearchGroup(children: queries),
        for (final category in ProgramIdlCategory.values)
          if (groups[category] case final rows?)
            ProgramIdlSearchGroup(
              heading: programIdlCategoryLabel(l10n, category),
              children: rows,
            ),
      ],
    );
  }
}
