import 'package:application/account.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../program.dart';
import '../routing/token_list.dart';
import 'token_detail_tile.dart';

class TokenProgramTile extends ConsumerWidget {
  const TokenProgramTile({super.key, required this.programId});

  final String programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metadata = ref
        .watch(programMetadataProvider(programId))
        .asData
        ?.value;
    return TokenDetailTile(
      leading: ProgramAvatar(logo: metadata?.logo),
      title: Text(
        metadata?.name?.value ??
            AppLocalizations.of(context).accountKindProgram,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Tooltip(
          message: programId,
          excludeFromSemantics: true,
          child: Text(programId, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ),
      onTap: () {
        AccountDetailRoute.open(context, AccountAddress.fromBase58(programId));
      },
    );
  }
}
