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
    return ButtonGroupMenu.grouped(
      groups: [
        (
          heading: l10n.transactionCreationSystemProgram,
          actions: [
            (
              label: l10n.transactionCreationTransferSol,
              icon: Icons.send,
              onPressed: () {
                const TransferSolInstructionEditRoute().push<void>(context);
              },
            ),
          ],
        ),
        (
          heading: l10n.transactionCreationTokenPrograms,
          actions: [
            (
              label: l10n.transactionCreationTransferChecked,
              icon: Icons.swap_horiz,
              onPressed: () {
                const TransferCheckedInstructionEditRoute().push<void>(context);
              },
            ),
            (
              label: l10n.transactionCreationBurnChecked,
              icon: Icons.local_fire_department_outlined,
              onPressed: () {
                const BurnCheckedInstructionEditRoute().push<void>(context);
              },
            ),
            (
              label: l10n.transactionCreationCloseAccount,
              icon: Icons.close,
              onPressed: () {
                const CloseAccountInstructionEditRoute().push<void>(context);
              },
            ),
          ],
        ),
        (
          heading: l10n.transactionCreationAssociatedTokenProgram,
          actions: [
            (
              label: l10n.transactionCreationCreateIdempotent,
              icon: Icons.add_card,
              onPressed: () {
                const CreateIdempotentInstructionEditRoute().push<void>(
                  context,
                );
              },
            ),
          ],
        ),
        (
          heading: l10n.transactionCreationMemoProgram,
          actions: [
            (
              label: l10n.transactionCreationMemo,
              icon: Icons.notes,
              onPressed: () {
                const MemoInstructionEditRoute().push<void>(context);
              },
            ),
          ],
        ),
        (
          heading: l10n.transactionCreationMplCoreProgram,
          actions: [
            (
              label: l10n.transactionCreationMplCoreTransferV1,
              icon: Icons.north_east,
              onPressed: () {
                const MplCoreTransferV1InstructionEditRoute().push<void>(
                  context,
                );
              },
            ),
          ],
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
