import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../form.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token/token_account_avatar.dart';
import '../../token/token_avatar.dart';
import '../../token/token_detail_field.dart';
import '../../transaction/instruction_dialog_title.dart';
import '../../transaction/transaction_wallet_address.dart';
import '../../transaction/transfer_field_avatar.dart';
import 'burn_checked_instruction_edit_view_model.dart';

class BurnCheckedInstructionEditView extends ConsumerWidget {
  const BurnCheckedInstructionEditView({
    super.key,
    this.index,
    this.initialMint,
    this.initialAccount,
    required this.onSaved,
  });

  final int? index;
  final MintAccountAddress? initialMint;
  final TokenAccountAddress? initialAccount;
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = burnCheckedInstructionEditViewModelProvider(
      index,
      initialMint: initialMint,
      initialAccount: initialAccount,
    );
    final form = ref.watch(provider);
    final model = ref.read(provider.notifier);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final material = MaterialLocalizations.of(context);
    final selected = form?.selected;
    final current = selected?.account;
    final title = InstructionDialogTitle(
      title: l10n.burnCheckedInstructionEditTitle,
      index: index,
      program: switch (current?.program) {
        TokenProgram.original => l10n.transactionCreationTokenProgram,
        TokenProgram.token2022 => l10n.transactionCreationToken2022,
        null => l10n.transactionCreationTokenPrograms,
      },
    );
    final submit = TextButton(
      onPressed:
          selected == null || form!.accounts.hasError || form.accounts.isLoading
          ? null
          : () {
              if (model.save()) onSaved();
            },
      child: Text(
        index == null
            ? l10n.burnCheckedInstructionAdd
            : l10n.burnCheckedInstructionSave,
      ),
    );
    final balance = selected == null
        ? null
        : formatDecimal(
            selected.available.toDecimalString(selected.mint.decimals),
            l10n.localeName,
          );
    final symbol = selected?.info.symbol?.value.trim();
    final available = balance == null
        ? null
        : l10n.burnCheckedInstructionAvailable(
            symbol == null || symbol.isEmpty
                ? balance
                : l10n.tokenAmountWithSymbol(balance, symbol),
          );
    final content = switch (form?.accounts) {
      null => Text(l10n.burnCheckedInstructionUnavailable),
      AsyncValue(:final value?) when value.isEmpty => Text(
        initialAccount == null && index == null
            ? l10n.burnCheckedInstructionNoAccounts
            : l10n.burnCheckedInstructionUnavailable,
      ),
      AsyncValue(:final value?) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (form!.accounts.hasError)
            const Center(child: CircularProgressIndicator()),
          if (initialAccount != null && selected != null)
            TransactionWalletAddress(
              label: l10n.burnCheckedInstructionFixedAccount,
              address: selected.account.address.value,
              avatar: TokenAccountAvatar(
                owner: selected.account.owner,
                info: selected.info,
              ),
              name: selected.info.name?.value,
              supportingText: available,
            )
          else
            DropdownMenuFormField<TokenAccountAddress>(
              key: ValueKey(current?.address),
              initialSelection: current?.address,
              decorationBuilder: (context, controller) => InputDecoration(
                helperMaxLines: 3,
                prefixIcon: selected == null
                    ? null
                    : TransferFieldAvatar(
                        child: TokenAccountAvatar(
                          owner: selected.account.owner,
                          info: selected.info,
                        ),
                      ),
              ),
              onSelected: model.selectAccount,
              selectOnly: true,
              expandedInsets: EdgeInsets.zero,
              label: Text(l10n.burnCheckedInstructionAccount),
              helperText: available ?? l10n.burnCheckedInstructionRequired,
              dropdownMenuEntries: [
                for (final item in value)
                  DropdownMenuEntry(
                    value: item.account.address,
                    leadingIcon: TokenAccountAvatar(
                      owner: item.account.owner,
                      info: item.info,
                    ),
                    label: item.account.address.value.toBase58(),
                    labelWidget: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.account.address.value.toBase58(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          item.info.name?.value ??
                              item.info.symbol?.value ??
                              item.mint.address.value.toBase58(),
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
          if (selected != null) ...[
            TransactionWalletAddress(
              label: l10n.burnCheckedInstructionMint,
              address: selected.mint.address.value,
              avatar: TokenAvatar(selected.info),
              name: selected.info.name?.value,
            ),
            TransactionWalletAddress(
              label: l10n.burnCheckedInstructionAuthority,
              address: selected.account.owner,
            ),
            TextFormField(
              key: ValueKey((selected.account.address, form.maxSelected)),
              initialValue: form.amount,
              readOnly: form.maxSelected,
              onChanged: model.editAmount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.burnCheckedInstructionAmount,
                suffixText: symbol,
                suffixIcon: form.maxSelected
                    ? IconButton(
                        tooltip: l10n.burnCheckedInstructionClearMax,
                        onPressed: model.toggleMax,
                        icon: const Icon(Icons.close),
                      )
                    : TextButton(
                        onPressed: model.toggleMax,
                        child: Text(l10n.burnCheckedInstructionMax),
                      ),
                helperText: l10n.burnCheckedInstructionRequired,
                errorMaxLines: 3,
                errorText: form.submitted && form.parsedAmount == null
                    ? l10n.burnCheckedInstructionInvalidAmount
                    : null,
              ),
            ),
            TokenDetailField(
              label: l10n.burnCheckedInstructionDecimals,
              value: Text(selected.mint.decimals.value.toString()),
            ),
            Text(
              l10n.burnCheckedInstructionWarning,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ],
      ),
      AsyncLoading() ||
      AsyncError() => const Center(child: CircularProgressIndicator()),
    };
    return DiscardChangesScope(
      hasChanges: form?.hasChanges ?? false,
      locked: false,
      child: Bp.of(context).isAtLeast(Bp.medium)
          ? AlertDialog(
              title: title,
              scrollable: true,
              content: SizedBox(
                width: DialogTheme.of(context).constraints?.maxWidth,
                child: content,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(material.cancelButtonLabel),
                ),
                submit,
              ],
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
