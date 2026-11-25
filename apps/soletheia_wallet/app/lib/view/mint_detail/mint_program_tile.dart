import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/token_list.dart';

class MintProgramTile extends StatelessWidget {
  const MintProgramTile({
    super.key,
    required this.programId,
    required this.fallbackTitle,
  });

  static const _radius = BorderRadius.all(Radius.circular(16));

  final String programId;
  final String fallbackTitle;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: _radius,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        title: Text(
          programName(AppLocalizations.of(context), programId) ?? fallbackTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(programId, maxLines: 1, overflow: TextOverflow.ellipsis),
        onTap: () {
          ProgramDetailRoute(programId: programId).goRelative(context);
        },
      ),
    );
  }
}
