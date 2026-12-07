import 'package:material_ui/material_ui.dart';

import '../../program.dart';
import '../../routing/program_idl_reference.dart';
import 'program_idl_index_entry.dart';

class ProgramIdlEntryTile extends StatelessWidget {
  const ProgramIdlEntryTile({
    super.key,
    required this.entry,
    required this.category,
    required this.selected,
    required this.borderRadius,
  });

  final ProgramIdlIndexEntry entry;
  final ProgramIdlCategory category;
  final bool selected;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        selected: selected,
        selectedTileColor: colors.secondaryContainer,
        selectedColor: colors.onSecondaryContainer,
        leading: entry.code == null ? null : Text(entry.id),
        title: Text(entry.name, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: entry.message == null
            ? null
            : Text(
                entry.message!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
        onTap: () {
          FocusScope.of(context).unfocus();
          ProgramIdlEntryRoute(
            category: category,
            entry: entry.id,
          ).open(context);
        },
      ),
    );
  }
}
