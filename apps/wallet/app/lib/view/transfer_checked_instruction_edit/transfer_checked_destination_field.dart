import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token/token_account_avatar.dart';
import '../../transaction/instruction_wallet_field.dart';
import '../../transaction/transaction_wallet_address.dart';
import '../../transaction/transfer_field_avatar.dart';
import '../../transaction/transfer_field_progress_indicator.dart';
import 'transfer_checked_instruction_edit_view_model.dart';

class TransferCheckedDestinationField extends ConsumerWidget {
  const TransferCheckedDestinationField({
    super.key,
    required this.index,
    required this.initialMint,
    required this.initialSource,
  });

  final int? index;
  final MintAccountAddress? initialMint;
  final TokenAccountAddress? initialSource;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = transferCheckedInstructionEditViewModelProvider(
      index,
      initialMint: initialMint,
      initialSource: initialSource,
    );
    final form = ref.watch(provider);
    final selected = form?.selected;
    final source = form?.sourceAccount;
    if (form == null || source == null || selected == null) {
      return const SizedBox.shrink();
    }
    final model = ref.read(provider.notifier);
    final l10n = AppLocalizations.of(context);
    final destination = form.validDestination;
    final error = switch (form.resolution) {
      AsyncData(value: OffCurveTransferCheckedOwner()) =>
        l10n.transferCheckedInstructionOffCurveOwner,
      AsyncError() when !form.checkingDestination =>
        l10n.transferCheckedDerivationFailed,
      _
          when form.submitted &&
              !form.checkingDestination &&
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
          plannedSupportingText:
              selected.info.name?.value ??
              selected.info.symbol?.value ??
              l10n.transferCheckedInstructionTokenAccount,
          onChanged: model.editDestination,
          label: l10n.transferCheckedInstructionDestination,
          helper: destination?.ownerAccountMissing == true
              ? l10n.transferCheckedInstructionMissingOwner
              : l10n.transferCheckedInstructionDestinationHint,
          scanTooltip: l10n.transferCheckedInstructionScanDestination,
          clearTooltip: l10n.transferInstructionClearDestination,
          error: error,
          prefixIcon: switch (destination) {
            _ when form.checkingDestination => TransferFieldProgressIndicator(
              semanticsLabel:
                  l10n.transferCheckedInstructionCheckingDestination,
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
