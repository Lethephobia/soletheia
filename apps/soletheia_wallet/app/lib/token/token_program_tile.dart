import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../routing/token_list.dart';
import 'token_detail_tile.dart';

class TokenProgramTile extends StatelessWidget {
  const TokenProgramTile({
    super.key,
    required this.programId,
    required this.fallbackTitle,
  });

  final String programId;
  final String fallbackTitle;

  @override
  Widget build(BuildContext context) {
    return TokenDetailTile(
      title: Text(
        programName(AppLocalizations.of(context), programId) ?? fallbackTitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(programId, maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: () {
        ProgramDetailRoute(programId: programId).goRelative(context);
      },
    );
  }
}
