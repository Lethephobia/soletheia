import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../form.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token/token_account_avatar.dart';
import '../../token/token_avatar.dart';
import '../../transaction/transfer_field_avatar.dart';
import 'transfer_checked_destination_field.dart';
import 'transfer_checked_instruction_edit_view_model.dart';

class TransferCheckedInstructionEditView extends ConsumerWidget {
  const TransferCheckedInstructionEditView({super.key, this.index});

  final int? index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = transferCheckedInstructionEditViewModelProvider(index);
    final form = ref.watch(provider);
    final model = ref.read(provider.notifier);
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final title = Text(l10n.transferCheckedInstructionEditTitle);
    final selected = form?.selected;
    final source = form?.sourceAccount;
    final balance = source == null || selected == null
        ? null
        : formatDecimal(
            source.amount.toDecimalString(selected.mint.decimals),
            l10n.localeName,
          );
    final submit = TextButton(
      onPressed: source == null || form!.checkingDestination
          ? null
          : () {
              if (model.save()) Navigator.of(context).pop();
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
          DropdownMenuFormField<MintAccountAddress>(
            initialSelection: selected?.mint.address,
            decorationBuilder: (context, controller) {
              return InputDecoration(
                prefixIcon: selected == null
                    ? null
                    : TransferFieldAvatar(child: TokenAvatar(selected.info)),
              );
            },
            onSelected: model.selectMint,
            selectOnly: true,
            expandedInsets: EdgeInsets.zero,
            label: Text(l10n.transferCheckedInstructionMint),
            helperText: switch (selected?.mint.program) {
              TokenProgram.original => l10n.transactionCreationTokenProgram,
              TokenProgram.token2022 => l10n.transactionCreationToken2022,
              null when form!.mint != null =>
                l10n.transferCheckedInstructionSourceUnavailable,
              null => l10n.transferCheckedInstructionRequired,
            },
            dropdownMenuEntries: [
              for (final item in value)
                DropdownMenuEntry(
                  value: item.mint.address,
                  leadingIcon: TokenAvatar(item.info),
                  label:
                      item.info.symbol?.value ??
                      item.info.name?.value ??
                      item.mint.address.value.toBase58(),
                  labelWidget: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (item.info.symbol?.value ?? item.info.name?.value
                          case final label?)
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      Text(
                        item.mint.address.value.toBase58(),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (selected != null) ...[
            DropdownMenuFormField<TokenAccountAddress>(
              key: ValueKey(selected.mint.address),
              initialSelection: source?.address,
              decorationBuilder: (context, controller) {
                return InputDecoration(
                  prefixIcon: source == null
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
              helperText: balance == null
                  ? l10n.transferCheckedInstructionSourceUnavailable
                  : l10n.transferCheckedInstructionBalance(
                      switch (selected.info.symbol?.value) {
                        null || '' => balance,
                        final symbol => l10n.tokenAmountWithSymbol(
                          balance,
                          symbol,
                        ),
                      },
                    ),
              dropdownMenuEntries: [
                for (final account in selected.accounts)
                  DropdownMenuEntry(
                    value: account.address,
                    leadingIcon: TokenAccountAvatar(
                      owner: account.owner,
                      info: selected.info,
                    ),
                    label: account.address.value.toBase58(),
                    labelWidget: Text(account.address.value.toBase58()),
                  ),
              ],
            ),
            TransferCheckedDestinationField(
              key: ValueKey(selected.mint.address.value),
              index: index,
            ),
            TextFormField(
              key: ValueKey((selected.mint.address, 'amount')),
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
                        selected.mint.decimals.value,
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
