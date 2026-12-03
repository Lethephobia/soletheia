import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../program/program_avatar.dart';
import '../../responsive.dart';
import '../../token/token_detail_field.dart';
import '../../wallet_account/wallet_account_menu_button.dart';
import 'program_account_section.dart';
import 'program_detail_view_model.dart';
import 'program_metadata_section.dart';

class ProgramDetailView extends ConsumerWidget {
  const ProgramDetailView({super.key, required this.programId, this.leading});

  static const _padding = EdgeInsets.all(16);
  static const _fieldSpacing = 12.0;
  static const _sectionSpacing = 24.0;
  final String programId;
  final Widget? leading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final surface = Theme.of(context).colorScheme.surface;
    final metadata = ref.watch(
      programDetailViewModelProvider(programId)
          .select((state) => state.metadata.asData?.value),
    );
    final scaffold = Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        leading: leading,
        backgroundColor: surface,
        title: Row(
          spacing: _fieldSpacing,
          children: [
            ProgramAvatar(logo: metadata?.logo),
            Flexible(
              child: Text(
                metadata?.name?.value ??
                    programName(l10n, programId) ??
                    l10n.programDetailTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: wide ? null : const [WalletAccountMenuButton()],
      ),
      body: SafeArea(
        child: DetailSelectionArea(
          child: ListView(
            key: PageStorageKey(programId),
            primary: false,
            padding: DetailPane.contentPaddingOf(context, _padding),
            children: [
              TokenDetailField(
                label: l10n.programDetailProgramId,
                value: CopyableAddress(
                  address: programId,
                  copyTooltip: l10n.programCopyId,
                  copiedMessage: l10n.programIdCopied,
                ),
              ),
              const SizedBox(height: _fieldSpacing),
              ProgramAccountSection(programId: programId),
              const SizedBox(height: _sectionSpacing),
              ProgramMetadataSection(programId: programId),
            ],
          ),
        ),
      ),
    );
    if (!wide) return scaffold;
    return Card.filled(
      color: surface,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: scaffold,
    );
  }
}
