import 'package:material_ui/material_ui.dart';

import '../../account/account_menu_button.dart';
import '../../account/copyable_address.dart';
import '../../l10n.dart';
import '../../responsive.dart';

class ProgramDetailView extends StatelessWidget {
  const ProgramDetailView({super.key, required this.programId});

  static const _padding = EdgeInsets.all(16);
  final String programId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;
    final scaffold = Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        backgroundColor: surface,
        title: Text(programName(l10n, programId) ?? l10n.programDetailTitle),
        actions: wide ? null : const [AccountMenuButton()],
      ),
      body: SafeArea(
        child: SelectionArea(
          child: ListView(
            padding: _padding,
            children: [
              Text(
                l10n.programDetailProgramId,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: CopyableAddress(
                  address: programId,
                  copyTooltip: l10n.programCopyId,
                  copiedMessage: l10n.programIdCopied,
                ),
              ),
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
