import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../token/token_account_avatar.dart';
import 'instruction_wallet_field.dart';
import 'transaction_wallet_address.dart';
import 'transfer_field_avatar.dart';
import 'transfer_field_progress_indicator.dart';

class TransferCheckedDestinationField extends StatelessWidget {
  const TransferCheckedDestinationField({
    super.key,
    required this.source,
    required this.info,
    required this.value,
    required this.label,
    required this.planned,
    required this.resolution,
    required this.submitted,
    required this.onChanged,
  });

  final TokenAccount source;
  final TokenDisplayInfo info;
  final String value;
  final String label;
  final Map<TokenAccountAddress, CreateIdempotentInstructionDraft> planned;
  final AsyncValue<TransferCheckedDestination?>? resolution;
  final bool submitted;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final destination = switch (resolution) {
      AsyncData(value: final ResolvedTransferCheckedDestination value) => value,
      _ => null,
    };
    final checking =
        resolution is AsyncLoading ||
        resolution?.error is TransferCheckedDestinationReadFailed;
    final error = switch (resolution) {
      AsyncData(value: OffCurveTransferCheckedOwner()) =>
        l10n.transferCheckedInstructionOffCurveOwner,
      AsyncError() when !checking => l10n.transferCheckedDerivationFailed,
      _ when submitted && !checking && destination == null =>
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
          value: value,
          address: destination?.fromOwner == true ? destination?.owner : null,
          planned: [
            for (final entry in planned.entries)
              if (entry.value.mint == source.mint &&
                  entry.value.tokenProgram == source.program &&
                  entry.key != source.address)
                entry.key.value,
          ],
          plannedSupportingText:
              info.name?.value ??
              info.symbol?.value ??
              l10n.transferCheckedInstructionTokenAccount,
          onChanged: onChanged,
          label: label,
          helper: destination?.ownerAccountMissing == true
              ? l10n.transferCheckedInstructionMissingOwner
              : l10n.transferCheckedInstructionDestinationHint,
          scanTooltip: l10n.transferCheckedInstructionScanDestination,
          clearTooltip: l10n.transferInstructionClearDestination,
          error: error,
          prefixIcon: switch (destination) {
            _ when checking => TransferFieldProgressIndicator(
              semanticsLabel:
                  l10n.transferCheckedInstructionCheckingDestination,
            ),
            ResolvedTransferCheckedDestination(
              fromOwner: false,
              :final owner,
            ) =>
              TransferFieldAvatar(
                child: TokenAccountAvatar(info: info, owner: owner),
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
              info: info,
            ),
            supportingText: destination.requiresCreation
                ? l10n.transferCheckedInstructionCreate
                : null,
          ),
      ],
    );
  }
}
