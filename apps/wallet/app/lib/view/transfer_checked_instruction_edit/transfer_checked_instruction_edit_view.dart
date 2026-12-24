import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../form.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token/token_account_avatar.dart';
import '../../token/token_amount_label.dart';
import '../../token/token_detail_field.dart';
import '../../transaction/instruction_dialog_title.dart';
import '../../transaction/transaction_wallet_address.dart';
import '../../transaction/transfer_checked_destination_field.dart';
import '../../transaction/transfer_field_avatar.dart';
import 'transfer_checked_instruction_edit_view_model.dart';
import 'transfer_checked_mint_field.dart';
import 'transfer_checked_nft_info_view_model.dart';

class TransferCheckedInstructionEditView extends ConsumerWidget {
  const TransferCheckedInstructionEditView({
    super.key,
    this.index,
    this.initialMint,
    this.initialSource,
    required this.onSaved,
  });

  final int? index;
  final MintAccountAddress? initialMint;
  final TokenAccountAddress? initialSource;
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = transferCheckedInstructionEditViewModelProvider(
      index,
      initialMint: initialMint,
      initialSource: initialSource,
    );
    final form = ref.watch(provider);
    final model = ref.read(provider.notifier);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final material = MaterialLocalizations.of(context);
    final selected = form?.selected;
    final nft = selected?.nft;
    final nftInfo = nft == null
        ? null
        : ref.watch(transferCheckedNftInfoViewModelProvider(nft));
    final title = InstructionDialogTitle(
      title: l10n.transferCheckedInstructionEditTitle,
      index: index,
      program: switch (selected?.program) {
        TokenProgram.original => l10n.transactionCreationTokenProgram,
        TokenProgram.token2022 => l10n.transactionCreationToken2022,
        null => l10n.transactionCreationTokenPrograms,
      },
    );
    final source = form?.sourceAccount;
    final balance = source == null || selected == null
        ? null
        : formatDecimal(
            source.amount.toDecimalString(selected.decimals),
            l10n.localeName,
          );
    final submit = TextButton(
      onPressed: source == null || form!.checkingDestination
          ? null
          : () {
              if (model.save()) onSaved();
            },
      child: Text(
        index == null
            ? l10n.transferCheckedInstructionAdd
            : l10n.transferCheckedInstructionSave,
      ),
    );

    final content = switch (form?.sources) {
      null => Text(l10n.transferCheckedInstructionUnavailable),
      AsyncValue(:final value?) when value.isEmpty => Text(
        l10n.transferCheckedInstructionNoSources,
      ),
      AsyncValue(:final value?) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (nftInfo != null && source != null)
            TransactionWalletAddress(
              label: l10n.transferCheckedInstructionNftSource,
              address: source.address.value,
              avatar: TokenAccountAvatar(owner: source.owner, info: nftInfo),
            )
          else
            DropdownMenuFormField<TokenAccountAddress>(
              key: ValueKey(selected?.address),
              initialSelection: source?.address,
              decorationBuilder: (context, controller) {
                return InputDecoration(
                  prefixIcon: source == null || selected == null
                      ? null
                      : TransferFieldAvatar(
                          child: TokenAccountAvatar(
                            info: selected.info,
                            owner: source.owner,
                          ),
                        ),
                );
              },
              onSelected: model.selectSource,
              selectOnly: true,
              expandedInsets: EdgeInsets.zero,
              label: Text(l10n.transferCheckedInstructionSource),
              helperText: switch (balance) {
                null when form!.source != null =>
                  l10n.transferCheckedInstructionSourceUnavailable,
                null => l10n.transferCheckedInstructionRequired,
                final value => l10n.transferCheckedInstructionBalance(
                  switch (selected?.info.symbol?.value) {
                    null || '' => value,
                    final symbol => l10n.tokenAmountWithSymbol(value, symbol),
                  },
                ),
              },
              dropdownMenuEntries: [
                for (final item in value)
                  if (selected == null || item.address == selected.address)
                    for (final account in item.accounts)
                      DropdownMenuEntry(
                        value: account.address,
                        leadingIcon: TokenAccountAvatar(
                          owner: account.owner,
                          info: item.info,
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
                              item.info.name?.value ??
                                  item.info.symbol?.value ??
                                  l10n.transferCheckedInstructionTokenAccount,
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
          TransferCheckedMintField(
            choices: value,
            selected: selected,
            selectedNftInfo: nftInfo,
            onSelected: model.selectMint,
          ),
          if (selected != null) ...[
            if (source != null)
              TransferCheckedDestinationField(
                key: ValueKey(selected.address.value),
                source: source,
                info: nftInfo ?? selected.info,
                label: l10n.transferCheckedInstructionDestination,
                value: form!.destination,
                resolution: form.resolution,
                planned: form.planned,
                submitted: form.submitted,
                onChanged: model.editDestination,
              ),
            if (nftInfo != null && source != null)
              TokenDetailField(
                label: l10n.transferCheckedInstructionNftAmount,
                value: TokenAmountLabel(
                  amount: source.amount.toDecimalString(selected.decimals),
                  symbol: nftInfo.symbol,
                  symbolStyle: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else if (nftInfo == null)
              TextFormField(
                key: ValueKey((selected.address, 'amount')),
                initialValue: form!.amount,
                onChanged: model.editAmount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.transferCheckedInstructionAmount,
                  suffixText: selected.info.symbol?.value,
                  helperText: l10n.transferCheckedInstructionRequired,
                  errorMaxLines: 3,
                  errorText: form.submitted && form.parsedAmount == null
                      ? l10n.transferCheckedInstructionInvalidAmount(
                          selected.decimals.value,
                        )
                      : null,
                ),
              ),
          ],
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
