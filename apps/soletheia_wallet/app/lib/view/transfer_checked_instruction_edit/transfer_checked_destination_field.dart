import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token/token_account_avatar.dart';
import '../../transaction/instruction_wallet_field.dart';
import '../../transaction/transaction_wallet_address.dart';
import '../../transaction/transfer_field_avatar.dart';
import 'transfer_checked_instruction_edit_view_model.dart';

class TransferCheckedDestinationField extends ConsumerWidget {
  const TransferCheckedDestinationField({super.key, required this.index});

  final int? index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = transferCheckedInstructionEditViewModelProvider(index);
    final form = ref.watch(provider);
    final selected = form?.selected;
    final source = form?.sourceAccount;
    if (form == null || source == null || selected == null) {
      return const SizedBox.shrink();
    }
    final model = ref.read(provider.notifier);
    final l10n = AppLocalizations.of(context);
    final destination = form.validDestination;
    final unknown =
        form.resolution is AsyncData &&
        form.resolution?.value is UnconfirmedTransferCheckedOwner;
    final error = switch (form.resolution) {
      AsyncError() when !form.checkingDestination =>
        l10n.transferCheckedDerivationFailed,
      _
          when form.submitted &&
              !form.checkingDestination &&
              !unknown &&
              destination == null =>
        l10n.transferCheckedInstructionInvalidDestination,
      _ => null,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        InstructionWalletField(
          source: source.owner,
          includeSource: !source.isAssociated,
          value: form.destination,
          address: destination?.fromOwner == true ? destination?.owner : null,
          planned: form.plannedAddresses,
          onChanged: model.editDestination,
          onOwnerSelected: (owner) {
            model.editDestination(owner.toBase58(), asOwner: true);
          },
          label: l10n.transferCheckedInstructionDestination,
          helper: unknown
              ? l10n.transferCheckedInstructionUnknown
              : l10n.transferCheckedInstructionDestinationHint,
          scanTooltip: l10n.transferCheckedInstructionScanDestination,
          clearTooltip: l10n.transferInstructionClearDestination,
          error: error,
          prefixIcon: switch (destination) {
            _ when form.checkingDestination => const Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(),
            ),
            ResolvedTransferCheckedDestination(
              fromOwner: false,
              :final owner,
            ) =>
              TransferFieldAvatar(
                child: TokenAccountAvatar(info: selected.info, owner: owner),
              ),
            _ => null,
          },
        ),
        if (unknown)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () {
                model.editDestination(form.destination, asOwner: true);
              },
              child: Text(l10n.transferCheckedInstructionUseOwner),
            ),
          ),
        if (destination != null && destination.fromOwner)
          TransactionWalletAddress(
            label: l10n.transferCheckedInstructionAssociated,
            address: destination.address.value,
            avatar: TokenAccountAvatar(
              owner: destination.owner,
              info: selected.info,
            ),
            supportingText: destination.requiresCreation
                ? l10n.transferCheckedInstructionCreate
                : null,
          ),
      ],
    );
  }
}
