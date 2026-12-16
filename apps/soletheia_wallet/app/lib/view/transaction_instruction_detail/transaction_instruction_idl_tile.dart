import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../program.dart';
import '../../routing/transaction_history.dart';
import '../../token/token_detail_tile.dart';

class TransactionInstructionIdlTile extends StatelessWidget {
  const TransactionInstructionIdlTile({
    super.key,
    required this.programId,
    required this.source,
    required this.definition,
  });

  static const _avatarRadius = 18.0;

  final AccountAddress programId;
  final ProgramIdlSource source;
  final ProgramIdlInstruction definition;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return TokenDetailTile(
      leading: CircleAvatar(
        radius: _avatarRadius,
        backgroundColor: colors.surfaceContainerLowest,
        foregroundColor: colors.onSurfaceVariant,
        child: const Icon(Icons.data_object),
      ),
      title: Text(
        definition.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(programIdlSourceLabel(l10n, source)),
      onTap: () {
        TransactionInstructionIdlRoute.fromId(
          programId: programId.toBase58(),
          id: definition.id,
        ).goRelative(context);
      },
    );
  }
}
