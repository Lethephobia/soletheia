import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../button_group.dart';
import '../../l10n.dart';
import '../../token/mint_display_info_view_model.dart';
import '../../token/token_amount_label.dart';
import '../../token/token_detail_field.dart';
import '../../transaction/transfer_checked_destination_field.dart';
import 'close_account_balance_action.dart';
import 'close_account_instruction_edit_view_model.dart';

class CloseAccountBalanceFields extends ConsumerWidget {
  const CloseAccountBalanceFields({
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
    final action = form.action;
    if (action == null) {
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
        if (form.availableActions.length > 1)
          ConnectedButtonGroup(
            label: l10n.closeAccountInstructionRemainingTokens,
            options: form.availableActions,
            value: action,
            labelFor: (option) => switch (option) {
              CloseAccountBalanceAction.transferChecked =>
                l10n.closeAccountInstructionTransferChecked,
              CloseAccountBalanceAction.burnChecked =>
                l10n.closeAccountInstructionBurnChecked,
            },
            onChanged: ref.read(provider.notifier).selectAction,
          )
        else if (action == CloseAccountBalanceAction.burnChecked)
          TokenDetailField(
            label: l10n.closeAccountInstructionRemainingTokens,
            value: Text(l10n.closeAccountInstructionBurnChecked),
          ),
        if (action == CloseAccountBalanceAction.transferChecked)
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
                action == CloseAccountBalanceAction.burnChecked
                    ? l10n.closeAccountInstructionBurnWarning
                    : l10n.closeAccountInstructionTransfer,
                style: theme.textTheme.bodySmall?.copyWith(color: supporting),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
