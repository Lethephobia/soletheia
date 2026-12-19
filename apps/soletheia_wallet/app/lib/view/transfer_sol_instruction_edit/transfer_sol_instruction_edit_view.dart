import 'package:application/account.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account/account_address_avatar.dart';
import '../../form.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../routing/root.dart';
import '../../transaction/transfer_field_avatar.dart';
import 'transfer_sol_destination_field.dart';
import 'transfer_sol_instruction_edit_view_model.dart';

class TransferSolInstructionEditView extends ConsumerWidget {
  const TransferSolInstructionEditView({super.key, this.index});

  final int? index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = transferSolInstructionEditViewModelProvider(index);
    final form = ref.watch(provider);
    final model = ref.read(provider.notifier);
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final title = Text(l10n.transferSolInstructionEditTitle);
    final submit = TextButton(
      onPressed: form == null
          ? null
          : () {
              if (model.save()) Navigator.of(context).pop();
            },
      child: Text(
        index == null
            ? l10n.transferSolInstructionAdd
            : l10n.transferSolInstructionSave,
      ),
    );
    final content = form == null
        ? Text(l10n.transferSolInstructionUnavailable)
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              TextFormField(
                initialValue: form.source.toBase58(),
                readOnly: true,
                maxLines: null,
                decoration: InputDecoration(
                  labelText: l10n.transferSolInstructionSource,
                  prefixIcon: TransferFieldAvatar(
                    child: AccountAddressAvatar(address: form.source),
                  ),
                  helperText: switch (form.balance?.value) {
                    final balance? => l10n.transferSolInstructionBalance(
                      formatDecimal(
                        balance.toSol().toDecimalString(),
                        l10n.localeName,
                      ),
                    ),
                    null => l10n.transferSolInstructionBalancePending,
                  },
                  suffixIcon: form.balance?.hasError == true
                      ? Center(
                          widthFactor: 1,
                          child: SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              semanticsLabel: l10n.tokenBalancesRefreshing,
                            ),
                          ),
                        )
                      : null,
                ),
              ),
              TransferSolDestinationField(
                source: form.source,
                value: form.destination,
                address: form.validatedDestination.address,
                error: form.destinationError,
                onChanged: model.editDestination,
                onScan: () async {
                  FocusScope.of(context).unfocus();
                  final address = await const ScanRoute(addressOnly: true)
                      .push<AccountAddress>(context);
                  if (context.mounted && address != null) {
                    model.editDestination(address.toBase58());
                  }
                },
              ),
              TextFormField(
                key: ValueKey(form.isMax),
                initialValue: form.isMax
                    ? l10n.transferSolInstructionMax
                    : form.amount,
                readOnly: form.isMax,
                onChanged: model.editAmount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.transferSolInstructionAmount,
                  suffixText: l10n.tokenSolUnit,
                  suffixIcon: form.isMax
                      ? IconButton(
                          tooltip: l10n.transferSolInstructionClearMax,
                          onPressed: model.toggleMax,
                          icon: const Icon(Icons.clear),
                        )
                      : TextButton(
                          onPressed: form.canUseMax ? model.toggleMax : null,
                          child: Text(l10n.transferSolInstructionMax),
                        ),
                  helperMaxLines: 3,
                  helperText: switch (form) {
                    _ when form.isMax => l10n.transferSolInstructionMaxHint,
                    _ when !form.canUseMax =>
                      l10n.transferSolInstructionMaxInUse,
                    _ => l10n.transferSolInstructionRequired,
                  },
                  errorMaxLines: 3,
                  errorText: form.invalidAmount
                      ? l10n.transferSolInstructionInvalidAmount
                      : null,
                ),
              ),
            ],
          );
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
