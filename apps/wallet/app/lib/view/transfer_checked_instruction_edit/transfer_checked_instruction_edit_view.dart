import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../form.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token/token_account_avatar.dart';
import '../../token/token_avatar.dart';
import '../../transaction/instruction_dialog_title.dart';
import '../../transaction/transfer_checked_destination_field.dart';
import '../../transaction/transfer_field_avatar.dart';
import 'transfer_checked_instruction_edit_view_model.dart';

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
    final title = InstructionDialogTitle(
      title: l10n.transferCheckedInstructionEditTitle,
      index: index,
      program: switch (selected?.mint.program) {
        TokenProgram.original => l10n.transactionCreationTokenProgram,
        TokenProgram.token2022 => l10n.transactionCreationToken2022,
        null => l10n.transactionCreationTokenPrograms,
      },
    );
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
          DropdownMenuFormField<TokenAccountAddress>(
            key: ValueKey(selected?.mint.address),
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
                if (selected == null ||
                    item.mint.address == selected.mint.address)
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
            helperText: l10n.transferCheckedInstructionRequired,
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
                          style: theme.textTheme.bodyLarge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      Text(
                        item.mint.address.value.toBase58(),
                        style:
                            item.info.symbol == null && item.info.name == null
                            ? theme.textTheme.bodyLarge
                            : theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (selected != null) ...[
            if (source != null)
              TransferCheckedDestinationField(
                key: ValueKey(selected.mint.address.value),
                source: source,
                info: selected.info,
                label: l10n.transferCheckedInstructionDestination,
                value: form!.destination,
                resolution: form.resolution,
                planned: form.planned,
                submitted: form.submitted,
                onChanged: model.editDestination,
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
