import 'package:application/program.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';
import 'program_account_section.dart';
import 'program_detail_title.dart';
import 'program_detail_view_model.dart';
import 'program_idl_tile.dart';
import 'program_metadata_section.dart';

class ProgramDetailView extends ConsumerWidget {
  const ProgramDetailView({
    super.key,
    required this.account,
    this.leading,
    this.progress,
  });

  static const _padding = EdgeInsets.all(16);
  static const _fieldSpacing = 12.0;
  final ProgramAccount account;
  final Widget? leading;
  final Widget? progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final programId = account.address.toBase58();
    final l10n = AppLocalizations.of(context);
    final displayInfo = ref.watch(
      programDetailViewModelProvider(programId)
          .select((state) => state.displayInfo),
    );
    final name = displayInfo.name?.value;
    return TokenDetailScaffold(
      address: programId,
      leading: leading,
      progress: progress,
      title: l10n.accountKindProgram,
      flexibleTitle: name == null
          ? null
          : ProgramDetailTitle(name: name, logo: displayInfo.logo),
      body: DetailPaneContent.sliver(
        padding: _padding,
        sliver: SliverList.list(
          children: [
            const AccountTransactionsButton(),
            const SizedBox(height: _fieldSpacing),
            TokenDetailField(
              label: l10n.programDetailProgramId,
              value: CopyableAddress(
                address: programId,
                copyTooltip: l10n.programCopyId,
                copiedMessage: l10n.programIdCopied,
              ),
            ),
            const SizedBox(height: _fieldSpacing),
            ProgramAccountSection(account: account),
            ProgramIdlTile(programId: programId),
            ProgramMetadataSection(programId: programId),
          ],
        ),
      ),
    );
  }
}
