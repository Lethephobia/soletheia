import 'package:material_ui/material_ui.dart';

import '../../button_group/button_group_menu.dart';
import '../../l10n.dart';
import '../../routing/root.dart';

class AddInstructionButton extends StatelessWidget {
  const AddInstructionButton({super.key, required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ButtonGroupMenu(
      actions: [
        (
          label: l10n.transactionCreationTransferSol,
          icon: Icons.send,
          onPressed: () {
            const TransferSolInstructionEditRoute().push<void>(context);
          },
        ),
        (
          label: l10n.transactionCreationTransferChecked,
          icon: Icons.swap_horiz,
          onPressed: null,
        ),
        (
          label: l10n.transactionCreationCreateIdempotent,
          icon: Icons.add_card,
          onPressed: null,
        ),
      ],
      builder: (toggle, _) {
        return OutlinedButton.icon(
          onPressed: enabled ? toggle : null,
          icon: const Icon(Icons.add),
          label: Text(l10n.transactionCreationAddInstructionLabel),
        );
      },
    );
  }
}
