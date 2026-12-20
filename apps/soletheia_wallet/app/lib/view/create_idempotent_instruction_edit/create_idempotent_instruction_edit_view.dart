import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../form.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token/token_avatar.dart';
import '../../transaction/instruction_dialog_title.dart';
import '../../transaction/instruction_wallet_field.dart';
import '../../transaction/transaction_wallet_address.dart';
import '../../transaction/transfer_field_avatar.dart';
import 'create_idempotent_associated_token_account.dart';
import 'create_idempotent_instruction_edit_view_model.dart';
import 'create_idempotent_mint_field.dart';

class CreateIdempotentInstructionEditView extends ConsumerWidget {
  const CreateIdempotentInstructionEditView({super.key, this.index});

  final int? index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = createIdempotentInstructionEditViewModelProvider(index);
    final form = ref.watch(provider);
    final model = ref.read(provider.notifier);
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final title = InstructionDialogTitle(
      title: l10n.createIdempotentInstructionEditTitle,
      index: index,
      program: l10n.transactionCreationAssociatedTokenProgram,
    );
    final submit = TextButton(
      onPressed: form == null || form.checkingMint
          ? null
          : () {
              if (model.save()) Navigator.of(context).pop();
            },
      child: Text(
        index == null
            ? l10n.createIdempotentInstructionAdd
            : l10n.createIdempotentInstructionSave,
      ),
    );
    final content = form == null
        ? Text(l10n.createIdempotentInstructionUnavailable)
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              TransactionWalletAddress(
                label: l10n.createIdempotentInstructionFunder,
                address: form.funder,
                supportingText: l10n.createIdempotentInstructionFunderHint,
              ),
              if ((form.walletAddress, form.validMint) case (
                final wallet?,
                final item?,
              ))
                CreateIdempotentAssociatedTokenAccount(
                  wallet: wallet,
                  mint: item.mint.address,
                  tokenProgram: item.mint.program,
                  info: item.info,
                ),
              InstructionWalletField(
                source: form.funder,
                includeSource: true,
                value: form.wallet,
                address: form.walletAddress,
                label: l10n.createIdempotentInstructionWallet,
                helper: l10n.createIdempotentInstructionRequired,
                error: form.submitted && form.walletAddress == null
                    ? l10n.createIdempotentInstructionInvalidWallet
                    : null,
                scanTooltip: l10n.createIdempotentInstructionScanWallet,
                clearTooltip: l10n.createIdempotentInstructionClearWallet,
                onChanged: model.editWallet,
              ),
              CreateIdempotentMintField(
                value: form.mint,
                suggestions: form.mintSuggestions,
                label: l10n.createIdempotentInstructionMint,
                helper: switch (form.validMint?.mint.program) {
                  TokenProgram.original => l10n.transactionCreationTokenProgram,
                  TokenProgram.token2022 => l10n.transactionCreationToken2022,
                  null => l10n.createIdempotentInstructionRequired,
                },
                error:
                    form.submitted &&
                        !form.checkingMint &&
                        form.validMint == null
                    ? l10n.createIdempotentInstructionInvalidMint
                    : null,
                prefixIcon: switch (form.mintAccount) {
                  AsyncData(value: final item?) => TransferFieldAvatar(
                    child: TokenAvatar(item.info),
                  ),
                  AsyncLoading() || AsyncError() => Padding(
                    padding: const EdgeInsets.all(12),
                    child: CircularProgressIndicator(
                      semanticsLabel:
                          l10n.createIdempotentInstructionCheckingMint,
                    ),
                  ),
                  AsyncData() || null => null,
                },
                scanTooltip: l10n.createIdempotentInstructionScanMint,
                clearTooltip: l10n.createIdempotentInstructionClearMint,
                onChanged: model.editMint,
              ),
            ],
          );
    return DiscardChangesScope(
      hasChanges: form?.hasChanges ?? false,
      locked: false,
      child: Bp.of(context).isAtLeast(Bp.medium)
          ? ScaffoldMessenger(
              child: Stack(
                children: [
                  AlertDialog(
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
                  ),
                  const Positioned.fill(
                    child: IgnorePointer(
                      child: Scaffold(backgroundColor: Colors.transparent),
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
