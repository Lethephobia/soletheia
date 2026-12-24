import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../nft.dart';
import '../../responsive.dart';
import '../../token/mint_display_info_view_model.dart';
import '../../token/sol_amount_label.dart';
import '../../token/token_account_avatar.dart';
import '../../token/token_amount_label.dart';
import '../../token/token_avatar.dart';
import '../../token/token_detail_field.dart';
import '../../token/token_detail_section.dart';
import '../../transaction/close_account_avatar.dart';
import '../../transaction/create_idempotent_associated_token_account_view_model.dart';
import '../../transaction/create_idempotent_mint_view_model.dart';
import '../../transaction/instruction_dialog_title.dart';
import '../../transaction/mpl_core_transfer_v1_asset_view_model.dart';
import '../../transaction/transfer_checked_mint_view_model.dart';
import 'transaction_review_address.dart';

class TransactionReviewInstructionDialog extends ConsumerWidget {
  const TransactionReviewInstructionDialog({
    super.key,
    required this.index,
    required this.instruction,
    required this.tokenOwners,
  });

  final int? index;
  final InstructionDraft instruction;
  final Map<(MintAccountAddress, TokenAccountAddress), AccountAddress>
  tokenOwners;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final supporting = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    String programName(TokenProgram program) {
      return switch (program) {
        TokenProgram.original => l10n.transactionCreationTokenProgram,
        TokenProgram.token2022 => l10n.transactionCreationToken2022,
      };
    }

    final String title;
    final String program;
    final List<Widget> fields;
    switch (instruction) {
      case MplCoreTransferV1InstructionDraft(
        :final asset,
        :final collection,
        :final payer,
        :final authority,
        :final newOwner,
      ):
        title = l10n.transactionCreationMplCoreTransferV1;
        program = l10n.transactionCreationMplCoreProgram;
        fields = [
          TransactionReviewAddress(
            label: l10n.transactionReviewAsset,
            address: asset.value,
            avatar: NftAvatar(
              ref.watch(mplCoreTransferV1AssetViewModelProvider(asset))?.nft,
            ),
          ),
          if (collection != null)
            TransactionReviewAddress(
              label: l10n.transactionReviewCollection,
              address: collection,
            ),
          TransactionReviewAddress(
            label: l10n.transactionReviewPayer,
            address: payer,
          ),
          TransactionReviewAddress(
            label: l10n.transactionReviewAuthority,
            address: authority,
          ),
          TransactionReviewAddress(
            label: l10n.transactionReviewNewOwner,
            address: newOwner,
          ),
        ];
      case MemoInstructionDraft(:final memo):
        title = l10n.transactionCreationMemo;
        program = l10n.transactionCreationMemoProgram;
        fields = [DetailValueText(memo.value)];
      case TransferSolInstructionDraft(
        :final source,
        :final destination,
        :final amount,
      ):
        title = l10n.transactionCreationTransferSol;
        program = l10n.transactionCreationSystemProgram;
        fields = [
          TransactionReviewAddress(
            label: l10n.transactionReviewSource,
            address: source,
          ),
          TransactionReviewAddress(
            label: l10n.transactionReviewDestination,
            address: destination,
          ),
          TokenDetailField(
            label: l10n.transactionReviewAmount,
            value: switch (amount) {
              FixedTransferSolAmount(:final lamports) => SolAmountLabel(
                selectable: true,
                lamports: lamports,
              ),
              MaxTransferSolAmount() => Text(l10n.transactionCreationMaxAmount),
            },
          ),
        ];
      case TransferCheckedInstructionDraft(
        :final tokenProgram,
        :final source,
        :final destination,
        :final authority,
        :final mint,
        :final amount,
        :final decimals,
      ):
        title = l10n.transactionCreationTransferChecked;
        program = programName(tokenProgram);
        final held = ref.watch(transferCheckedMintViewModelProvider(mint));
        final info = held?.info ?? const TokenDisplayInfo();
        Widget? avatar(TokenAccountAddress address) {
          final owner =
              tokenOwners[(mint, address)] ??
              held?.accounts
                  .where((account) => account.address == address)
                  .firstOrNull
                  ?.owner;
          return owner == null
              ? null
              : TokenAccountAvatar(owner: owner, info: info);
        }

        fields = [
          TransactionReviewAddress(
            label: l10n.transactionReviewSource,
            address: source.value,
            avatar: avatar(source),
          ),
          TransactionReviewAddress(
            label: l10n.transactionReviewMint,
            address: mint.value,
            avatar: TokenAvatar(info),
            name: info.name?.value,
          ),
          TransactionReviewAddress(
            label: l10n.transactionReviewDestination,
            address: destination.value,
            avatar: avatar(destination),
          ),
          TransactionReviewAddress(
            label: l10n.transactionReviewAuthority,
            address: authority,
          ),
          TokenDetailField(
            label: l10n.transactionReviewAmount,
            value: TokenAmountLabel(
              selectable: true,
              amount: amount.toDecimalString(decimals),
              symbol: info.symbol,
              symbolStyle: supporting,
            ),
          ),
        ];
      case BurnCheckedInstructionDraft(
        :final tokenProgram,
        :final account,
        :final mint,
        :final authority,
        :final amount,
        :final decimals,
      ):
        title = l10n.transactionCreationBurnChecked;
        program = programName(tokenProgram);
        final info = ref.watch(mintDisplayInfoViewModelProvider(mint));
        fields = [
          TransactionReviewAddress(
            label: l10n.transactionReviewBurnAccount,
            address: account.value,
            avatar: TokenAccountAvatar(
              owner: tokenOwners[(mint, account)] ?? authority,
              info: info,
            ),
          ),
          TransactionReviewAddress(
            label: l10n.transactionReviewMint,
            address: mint.value,
            avatar: TokenAvatar(info),
            name: info.name?.value,
          ),
          TransactionReviewAddress(
            label: l10n.transactionReviewAuthority,
            address: authority,
          ),
          TokenDetailField(
            label: l10n.transactionReviewAmount,
            value: TokenAmountLabel(
              selectable: true,
              amount: amount.toDecimalString(decimals),
              symbol: info.symbol,
              symbolStyle: supporting,
            ),
          ),
        ];
      case CloseAccountInstructionDraft(
        :final tokenProgram,
        :final account,
        :final destination,
        :final owner,
      ):
        title = l10n.transactionCreationCloseAccount;
        program = programName(tokenProgram);
        fields = [
          TransactionReviewAddress(
            label: l10n.transactionReviewCloseAccount,
            address: account.value,
            avatar: CloseAccountAvatar(
              account: account,
              tokenOwners: tokenOwners,
            ),
          ),
          TransactionReviewAddress(
            label: l10n.transactionReviewDestination,
            address: destination,
          ),
          TransactionReviewAddress(
            label: l10n.transactionReviewCloseOwner,
            address: owner,
          ),
        ];
      case CreateIdempotentInstructionDraft(
        :final wallet,
        :final tokenProgram,
        :final mint,
        :final funder,
      ):
        title = l10n.transactionCreationCreateIdempotent;
        program = l10n.transactionCreationAssociatedTokenProgram;
        final info =
            ref
                .watch(createIdempotentMintViewModelProvider(mint))
                .value
                ?.info ??
            const TokenDisplayInfo();
        final associated = ref.watch(
          createIdempotentAssociatedTokenAccountViewModelProvider(
            wallet: wallet,
            mint: mint,
            tokenProgram: tokenProgram,
          ),
        );
        fields = [
          TransactionReviewAddress(
            label: l10n.transactionReviewFunder,
            address: funder,
          ),
          switch (associated) {
            AsyncData(:final value) => TransactionReviewAddress(
              label: l10n.transactionReviewAssociated,
              address: value.value,
              avatar: TokenAccountAvatar(owner: wallet, info: info),
            ),
            AsyncLoading() => const Align(
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(),
              ),
            ),
            AsyncError() => Text(
              l10n.createIdempotentInstructionDerivationError,
            ),
          },
          TransactionReviewAddress(
            label: l10n.transactionReviewWallet,
            address: wallet,
          ),
          TransactionReviewAddress(
            label: l10n.transactionReviewMint,
            address: mint.value,
            avatar: TokenAvatar(info),
            name: info.name?.value,
            nameSuffix: programName(tokenProgram),
          ),
        ];
    }
    return AlertDialog(
      scrollable: true,
      title: InstructionDialogTitle(
        title: title,
        index: index,
        program: program,
      ),
      content: SizedBox(
        width: DialogTheme.of(context).constraints?.maxWidth,
        child: TokenDetailSection(spacing: 16, children: fields),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.transactionReviewInstructionClose),
        ),
      ],
    );
  }
}
