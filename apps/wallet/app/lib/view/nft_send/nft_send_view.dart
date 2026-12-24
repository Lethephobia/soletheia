import 'package:application/nft.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../form.dart';
import '../../l10n.dart';
import '../../nft.dart';
import '../../responsive.dart';
import '../../token/token_account_avatar.dart';
import '../../transaction/transaction_wallet_address.dart';
import '../../transaction/transfer_checked_destination_field.dart';
import '../mpl_core_transfer_v1_instruction_edit.dart';
import '../nft_detail/nft_detail_view_model.dart';
import 'nft_send_view_model.dart';

class NftSendView extends ConsumerWidget {
  const NftSendView({
    super.key,
    required this.assetId,
    this.index,
    required this.onSaved,
  });

  final String assetId;
  final int? index;
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = nftDetailViewModelProvider(assetId);
    if (ref.watch(detail.select((value) => value.transfer))
        case NftTransferV1Resolution(:final asset) when index == null) {
      return MplCoreTransferV1InstructionEditView(
        initialAsset: asset,
        onSaved: onSaved,
      );
    }
    final provider = nftSendViewModelProvider(assetId, index: index);
    final form = ref.watch(provider);
    final model = ref.read(provider.notifier);
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final title = Text(l10n.nftSendTitle);
    final submit = TextButton(
      onPressed: form == null || form.checkingDestination
          ? null
          : () {
              if (model.save()) onSaved();
            },
      child: Text(
        index == null ? l10n.nftSendAdd : l10n.nftSendSave,
      ),
    );
    final content = switch (form) {
      null
          when ref.watch(
            detail.select((value) => value.isLoading),
          ) =>
        const Center(child: CircularProgressIndicator()),
      null => Text(l10n.nftSendUnavailable),
      final form => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          TransactionWalletAddress(
            label: l10n.nftSendSource,
            address: form.transfer.source.address.value,
            avatar: TokenAccountAvatar(
              owner: form.transfer.source.owner,
              info: form.info,
            ),
          ),
          TransactionWalletAddress(
            label: l10n.nftSendMint,
            address: form.transfer.source.mint.value,
            name: form.info.name?.value ?? form.info.symbol?.value,
            avatar: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox.square(
                dimension: 48,
                child: NftArtwork(form.nft),
              ),
            ),
          ),
          TransferCheckedDestinationField(
            source: form.transfer.source,
            info: form.info,
            label: l10n.transferCheckedInstructionDestination,
            value: form.destination,
            resolution: form.resolution,
            planned: form.planned,
            submitted: form.submitted,
            onChanged: model.editDestination,
          ),
        ],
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
