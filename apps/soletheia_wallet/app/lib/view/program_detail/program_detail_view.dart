import 'package:material_ui/material_ui.dart';

import '../../account/account_menu_button.dart';
import '../../account/address_copy_button.dart';
import '../../l10n.dart';
import '../../responsive.dart';

class ProgramDetailView extends StatelessWidget {
  const ProgramDetailView({super.key, required this.programId});

  static const _padding = EdgeInsets.all(16);
  static const _spacing = 4.0;
  final String programId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final surface = Theme.of(context).colorScheme.surfaceContainer;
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
                style: Theme.of(context).textTheme.labelLarge,
              ),
              Row(
                spacing: _spacing,
                children: [
                  Flexible(child: Text(programId)),
                  AddressCopyButton(
                    address: programId,
                    tooltip: l10n.programCopyId,
                    copiedMessage: l10n.programIdCopied,
                  ),
                ],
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
