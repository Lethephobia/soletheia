import 'package:application/program.dart';
import 'package:material_ui/material_ui.dart';

import '../../routing/program_idl_reference.dart';
import 'program_idl_entry_title.dart';

class ProgramIdlEntryTile extends StatelessWidget {
  const ProgramIdlEntryTile({
    super.key,
    required this.entry,
    required this.description,
    required this.selected,
    required this.borderRadius,
  });

  final ProgramIdlEntry entry;
  final String? description;
  final bool selected;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final error = switch (entry) {
      IdlErrorEntry(:final value) => value,
      _ => null,
    };
    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        selected: selected,
        selectedTileColor: colors.secondaryContainer,
        selectedColor: colors.onSecondaryContainer,
        leading: error == null ? null : Text(error.code.toString()),
        title: Text(
          programIdlEntryTitle(entry),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: switch (description) {
          final text? => Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          null => null,
        },
        onTap: () {
          FocusScope.of(context).unfocus();
          ProgramIdlEntryRoute.fromId(entry.category, entry.id).open(context);
        },
      ),
    );
  }
}
