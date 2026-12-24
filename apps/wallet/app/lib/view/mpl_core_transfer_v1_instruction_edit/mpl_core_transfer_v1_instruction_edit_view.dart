import 'package:application/nft.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../form.dart';
import '../../l10n.dart';
import '../../nft.dart';
import '../../responsive.dart';
import '../../transaction/instruction_dialog_title.dart';
import '../../transaction/instruction_wallet_field.dart';
import '../../transaction/transaction_wallet_address.dart';
import '../../transaction/transfer_field_avatar.dart';
import '../../transaction/transfer_field_progress_indicator.dart';
import 'mpl_core_transfer_v1_instruction_edit_view_model.dart';

class MplCoreTransferV1InstructionEditView extends ConsumerWidget {
  const MplCoreTransferV1InstructionEditView({
    super.key,
    this.index,
    this.initialAsset,
    required this.onSaved,
  });

  final int? index;
  final NftAssetId? initialAsset;
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = mplCoreTransferV1InstructionEditViewModelProvider(
      index,
      initialAsset: initialAsset,
    );
    final form = ref.watch(provider);
    final model = ref.read(provider.notifier);
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final transfer = form?.transfer;
    final title = InstructionDialogTitle(
      title: l10n.mplCoreTransferV1InstructionEditTitle,
      index: index,
      program: l10n.transactionCreationMplCoreProgram,
    );
    final submit = TextButton(
      onPressed: form == null || transfer == null || form.checkingOwner
          ? null
          : () {
              if (model.save()) onSaved();
            },
      child: Text(
        index == null
            ? l10n.mplCoreTransferV1InstructionAdd
            : l10n.mplCoreTransferV1InstructionSave,
      ),
    );

    final content = switch (form?.assets) {
      null => Text(l10n.mplCoreTransferV1InstructionUnavailable),
      AsyncValue(:final value?) when value.isEmpty => Text(
        form!.asset == null
            ? l10n.mplCoreTransferV1InstructionEmpty
            : l10n.mplCoreTransferV1InstructionUnavailable,
      ),
      AsyncValue(:final value?) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          DropdownMenuFormField<NftAssetId>(
            key: ValueKey((transfer?.asset, value[transfer?.asset]?.nft.name)),
            initialSelection: transfer?.asset,
            decorationBuilder: (context, controller) {
              final nft = value[transfer?.asset]?.nft;
              return InputDecoration(
                prefixIcon: nft == null
                    ? null
                    : TransferFieldAvatar(child: NftAvatar(nft)),
                helperMaxLines: 3,
              );
            },
            onSelected: model.selectAsset,
            selectOnly: true,
            expandedInsets: EdgeInsets.zero,
            label: Text(l10n.mplCoreTransferV1InstructionAsset),
            helperText:
                transfer?.asset.value.toBase58() ??
                l10n.mplCoreTransferV1InstructionRequired,
            forceErrorText: form!.asset != null && transfer == null
                ? l10n.mplCoreTransferV1InstructionUnavailable
                : null,
            dropdownMenuEntries: [
              for (final (:nft, :transfer) in value.values)
                DropdownMenuEntry(
                  value: transfer.asset,
                  leadingIcon: NftAvatar(nft),
                  label: nftDisplayName(nft),
                  labelWidget: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nftDisplayName(nft),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (nft.name != null || nft.symbol != null)
                        Text(
                          nft.id.value.toBase58(),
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
          if (transfer?.collection case final collection?)
            TransactionWalletAddress(
              label: l10n.mplCoreTransferV1InstructionCollection,
              address: collection,
            ),
          TransactionWalletAddress(
            label: l10n.mplCoreTransferV1InstructionPayer,
            address: form.payer,
          ),
          TransactionWalletAddress(
            label: l10n.mplCoreTransferV1InstructionAuthority,
            address: transfer?.authority ?? form.payer,
          ),
          InstructionWalletField(
            source: form.payer,
            includeSource: false,
            value: form.newOwner,
            address: form.validatedOwner,
            label: l10n.mplCoreTransferV1InstructionNewOwner,
            helper: switch (form.ownerAccount) {
              AsyncData(value: null) =>
                l10n.mplCoreTransferV1InstructionMissingOwner,
              _ => l10n.mplCoreTransferV1InstructionNewOwnerHint,
            },
            scanTooltip: l10n.mplCoreTransferV1InstructionScanOwner,
            clearTooltip: l10n.mplCoreTransferV1InstructionClearOwner,
            prefixIcon: form.checkingOwner
                ? TransferFieldProgressIndicator(
                    semanticsLabel:
                        l10n.mplCoreTransferV1InstructionCheckingOwner,
                  )
                : null,
            error:
                form.submitted &&
                    !form.checkingOwner &&
                    form.validatedOwner == null
                ? l10n.mplCoreTransferV1InstructionInvalidOwner
                : null,
            onChanged: model.editNewOwner,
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
