import 'package:material_ui/material_ui.dart';

import '../../button_group.dart';
import '../../l10n.dart';
import '../../routing/program_idl_reference.dart';

class ProgramIdlReferenceActions extends StatelessWidget {
  const ProgramIdlReferenceActions({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StandardButtonGroup(
      actions: [
        (
          label: l10n.programIdlReferenceOverview,
          icon: Icons.info_outline,
          onPressed: () => const ProgramIdlOverviewRoute().open(context),
        ),
        (
          label: l10n.programIdlReferenceJson,
          icon: Icons.data_object,
          onPressed: () => const ProgramIdlJsonRoute().open(context),
        ),
      ],
    );
  }
}
