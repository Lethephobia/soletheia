import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token/mint_display_info_view_model.dart';
import '../../token/token_amount_label.dart';
import '../../token/token_detail_field.dart';
import '../../transaction/transfer_checked_destination_field.dart';
import 'close_account_instruction_edit_view_model.dart';

class CloseAccountTransferFields extends ConsumerWidget {
  const CloseAccountTransferFields({
    super.key,
    required this.index,
    required this.initialAccount,
  });

  final int? index;
  final TokenAccountAddress? initialAccount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = closeAccountInstructionEditViewModelProvider(
      index,
      initialAccount: initialAccount,
    );
    final form = ref.watch(provider);
    final source = form?.selected;
    final amount = form?.remainingAmount;
    if (form == null || source == null || amount == null) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final MintAccount mint;
    switch (form.mint) {
      case AsyncData(value: final value?):
        mint = value;
      case AsyncData(value: null):
        return Text(l10n.closeAccountInstructionMissingMint);
      case AsyncLoading() || AsyncError() || null:
        return const Center(child: CircularProgressIndicator());
    }
    if (!source.canTransferBeforeClose(mint)) {
      return Text(l10n.closeAccountInstructionCannotTransfer);
    }

    final info = ref.watch(mintDisplayInfoViewModelProvider(source.mint));
    final theme = Theme.of(context);
    final supporting = theme.colorScheme.onSurfaceVariant;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        TransferCheckedDestinationField(
          key: ValueKey(source.address),
          source: source,
          info: info,
          value: form.tokenDestination,
          label: l10n.closeAccountInstructionTokenDestination,
          planned: form.planned,
          resolution: form.resolution,
          submitted: form.submitted,
          onChanged: ref.read(provider.notifier).editTokenDestination,
        ),
        TokenDetailField(
          label: l10n.closeAccountInstructionAmount,
          value: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              TokenAmountLabel(
                amount: amount.toDecimalString(mint.decimals),
                symbol: info.symbol,
                symbolStyle: theme.textTheme.bodyMedium?.copyWith(
                  color: supporting,
                ),
              ),
              Text(
                l10n.closeAccountInstructionTransfer,
                style: theme.textTheme.bodySmall?.copyWith(color: supporting),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
