import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../form.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token/mint_display_info_view_model.dart';
import '../../token/token_account_avatar.dart';
import '../../transaction/instruction_dialog_title.dart';
import '../../transaction/instruction_wallet_field.dart';
import '../../transaction/transaction_wallet_address.dart';
import '../../transaction/transfer_field_avatar.dart';
import 'close_account_instruction_edit_view_model.dart';
import 'close_account_balance_fields.dart';

class CloseAccountInstructionEditView extends ConsumerWidget {
  const CloseAccountInstructionEditView({
    super.key,
    this.index,
    this.initialAccount,
    required this.onSaved,
  });

  final int? index;
  final TokenAccountAddress? initialAccount;
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = closeAccountInstructionEditViewModelProvider(
      index,
      initialAccount: initialAccount,
    );
    final form = ref.watch(provider);
    final model = ref.read(provider.notifier);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final material = MaterialLocalizations.of(context);
    final selected = form?.selected;
    final title = InstructionDialogTitle(
      title: l10n.closeAccountInstructionEditTitle,
      index: index,
      program: switch (selected?.program) {
        TokenProgram.original => l10n.transactionCreationTokenProgram,
        TokenProgram.token2022 => l10n.transactionCreationToken2022,
        null => l10n.transactionCreationTokenPrograms,
      },
    );
    final submit = TextButton(
      onPressed: form?.canSubmit == true
          ? () {
              if (model.save()) onSaved();
            }
          : null,
      child: Text(
        index == null
            ? l10n.closeAccountInstructionAdd
            : l10n.closeAccountInstructionSave,
      ),
    );
    final accounts = form?.accounts.value ?? const <TokenAccount>[];
    final infos = {
      for (final mint in accounts.map((item) => item.mint).toSet())
        mint: ref.watch(mintDisplayInfoViewModelProvider(mint)),
    };
    final balance = selected == null
        ? null
        : l10n.closeAccountInstructionBalance(
            formatDecimal(
              selected.lamports.toSol().toDecimalString(),
              l10n.localeName,
            ),
          );
    final content = switch (form?.accounts) {
      null => Text(l10n.closeAccountInstructionUnavailable),
      AsyncValue(:final value?) when value.isEmpty => Text(
        form!.initialAccount == null
            ? l10n.closeAccountInstructionNoAccounts
            : l10n.closeAccountInstructionUnavailable,
      ),
      AsyncValue(:final value?) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (form!.accounts.hasError)
            const Center(child: CircularProgressIndicator()),
          if (form.initialAccount != null && selected != null)
            TransactionWalletAddress(
              label: l10n.closeAccountInstructionFixedAccount,
              address: selected.address.value,
              avatar: TokenAccountAvatar(
                owner: selected.owner,
                info: infos[selected.mint]!,
              ),
              name: infos[selected.mint]?.name?.value,
              supportingText: balance,
            )
          else
            DropdownMenuFormField<TokenAccountAddress>(
              initialSelection: selected?.address,
              decorationBuilder: (context, controller) {
                return InputDecoration(
                  helperMaxLines: 3,
                  prefixIcon: selected == null
                      ? null
                      : TransferFieldAvatar(
                          child: TokenAccountAvatar(
                            owner: selected.owner,
                            info: infos[selected.mint]!,
                          ),
                        ),
                );
              },
              onSelected: model.selectAccount,
              selectOnly: true,
              expandedInsets: EdgeInsets.zero,
              label: Text(l10n.closeAccountInstructionAccount),
              helperText: balance ?? l10n.closeAccountInstructionRequired,
              dropdownMenuEntries: [
                for (final account in value)
                  DropdownMenuEntry(
                    value: account.address,
                    leadingIcon: TokenAccountAvatar(
                      owner: account.owner,
                      info: infos[account.mint]!,
                    ),
                    label: account.address.value.toBase58(),
                    labelWidget: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          account.address.value.toBase58(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          infos[account.mint]?.name?.value ??
                              infos[account.mint]?.symbol?.value ??
                              account.mint.value.toBase58(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          if (selected != null && form.remainingAmount == null)
            Text(l10n.closeAccountInstructionInvalidBalance)
          else if (form.hasRemainingTokens)
            CloseAccountBalanceFields(
              index: index,
              initialAccount: initialAccount,
            ),
          InstructionWalletField(
            includeSource: true,
            source: form.owner,
            value: form.destination,
            address: form.destinationAddress,
            label: form.hasRemainingTokens
                ? l10n.closeAccountInstructionSolDestination
                : l10n.closeAccountInstructionDestination,
            helper: l10n.closeAccountInstructionRequired,
            scanTooltip: l10n.closeAccountInstructionScanDestination,
            clearTooltip: l10n.closeAccountInstructionClearDestination,
            error: switch (form.destinationAddress) {
              _ when !form.submitted => null,
              null => l10n.closeAccountInstructionInvalidDestination,
              final value when value == selected?.address.value =>
                l10n.closeAccountInstructionSameDestination,
              _ => null,
            },
            onChanged: model.editDestination,
          ),
          TransactionWalletAddress(
            label: l10n.closeAccountInstructionOwner,
            address: form.owner,
          ),
        ],
      ),
      AsyncLoading() || AsyncError() => const Center(
        child: CircularProgressIndicator(),
      ),
    };
    return DiscardChangesScope(
      hasChanges: form?.hasChanges ?? false,
      locked: false,
      child: Bp.of(context).isAtLeast(Bp.medium)
          ? Dialog(
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 16,
                        children: [
                          Semantics(
                            namesRoute: true,
                            header: true,
                            child: DefaultTextStyle(
                              style: theme.textTheme.headlineSmall!,
                              child: title,
                            ),
                          ),
                          content,
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: OverflowBar(
                      alignment: MainAxisAlignment.end,
                      spacing: 8,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          child: Text(material.cancelButtonLabel),
                        ),
                        submit,
                      ],
                    ),
                  ),
                ],
              ),
            )
          : Dialog.fullscreen(
              child: Scaffold(
                appBar: AppBar(
                  leading: IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: material.closeButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  title: title,
                  actions: [submit],
                ),
                body: SafeArea(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [content],
                  ),
                ),
              ),
            ),
    );
  }
}
