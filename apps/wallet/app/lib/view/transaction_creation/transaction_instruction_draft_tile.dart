import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../nft.dart';
import '../../routing/root.dart';
import '../../routing/token_list.dart';
import '../../token/mint_display_info_view_model.dart';
import '../../token/token_account_avatar.dart';
import '../../token/token_avatar.dart';
import '../../transaction/close_account_avatar.dart';
import '../../transaction/create_idempotent_associated_token_account_view_model.dart';
import '../../transaction/create_idempotent_mint_view_model.dart';
import '../../transaction/instruction_address_label.dart';
import '../../transaction/mpl_core_transfer_v1_asset_view_model.dart';
import '../../transaction/transfer_checked_mint_view_model.dart';
import '../transaction_review/transaction_review_instruction_dialog.dart';
import 'draft_nfts_view_model.dart';
import 'draft_token_owners_view_model.dart';
import 'transaction_creation_view_model.dart';

class TransactionInstructionDraftTile extends ConsumerWidget {
  const TransactionInstructionDraftTile({
    super.key,
    required this.index,
    required this.instruction,
    required this.reorderable,
  });

  final int index;
  final InstructionDraft instruction;
  final bool reorderable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final model = ref.read(transactionCreationViewModelProvider.notifier);
    final String program;
    final String title;
    final String? trailingText;
    final Widget subtitle;

    Widget addresses(
      Widget firstAddress,
      Widget secondAddress, [
      Widget? associatedAddress,
    ]) {
      return Row(
        spacing: 4,
        children: [
          Expanded(child: firstAddress),
          if (associatedAddress != null)
            const Icon(Icons.add, size: 16)
          else
            const Icon(Icons.arrow_forward, size: 16),
          Expanded(child: secondAddress),
          if (associatedAddress != null) ...[
            const Icon(Icons.arrow_forward, size: 16),
            Expanded(child: associatedAddress),
          ],
        ],
      );
    }

    switch (instruction) {
      case TransferSolInstructionDraft(
        :final source,
        :final destination,
        amount: final transfer,
      ):
        program = l10n.transactionCreationSystemProgram;
        title = l10n.transactionCreationTransferSol;
        subtitle = addresses(
          InstructionAddressLabel(address: source),
          InstructionAddressLabel(address: destination),
        );
        trailingText = switch (transfer) {
          FixedTransferSolAmount(:final lamports) => l10n.tokenAmountWithSymbol(
            formatDecimal(
              lamports.toSol().toDecimalString(),
              l10n.localeName,
            ),
            l10n.tokenSolUnit,
          ),
          MaxTransferSolAmount() => l10n.transactionCreationMaxAmount,
        };
      case TransferCheckedInstructionDraft(
        :final source,
        :final destination,
        :final mint,
        amount: final transfer,
        :final decimals,
        :final tokenProgram,
      ):
        program = switch (tokenProgram) {
          TokenProgram.original => l10n.transactionCreationTokenProgram,
          TokenProgram.token2022 => l10n.transactionCreationToken2022,
        };
        title = l10n.transactionCreationTransferChecked;
        final held = ref.watch(transferCheckedMintViewModelProvider(mint));
        final info = held?.info ?? const TokenDisplayInfo();
        final tokenOwners = ref.watch(draftTokenOwnersViewModelProvider);
        Widget tokenAddress(TokenAccountAddress address) {
          final owner =
              tokenOwners[(mint, address)] ??
              held?.accounts
                  .where((account) => account.address == address)
                  .firstOrNull
                  ?.owner;
          return InstructionAddressLabel(
            address: address.value,
            avatar: owner == null
                ? null
                : TokenAccountAvatar(owner: owner, info: info),
          );
        }

        subtitle = addresses(tokenAddress(source), tokenAddress(destination));
        final value = formatDecimal(
          transfer.toDecimalString(decimals),
          l10n.localeName,
        );
        final symbol = info.symbol?.value.trim();
        trailingText = symbol == null || symbol.isEmpty
            ? value
            : l10n.tokenAmountWithSymbol(value, symbol);
      case BurnCheckedInstructionDraft(
        :final tokenProgram,
        :final account,
        :final authority,
        :final mint,
        amount: final burn,
        :final decimals,
      ):
        program = switch (tokenProgram) {
          TokenProgram.original => l10n.transactionCreationTokenProgram,
          TokenProgram.token2022 => l10n.transactionCreationToken2022,
        };
        title = l10n.transactionCreationBurnChecked;
        final info = ref.watch(mintDisplayInfoViewModelProvider(mint));
        subtitle = InstructionAddressLabel(
          address: account.value,
          avatar: TokenAccountAvatar(
            owner:
                ref.watch(draftTokenOwnersViewModelProvider)[(mint, account)] ??
                authority,
            info: info,
          ),
        );
        final value = formatDecimal(
          burn.toDecimalString(decimals),
          l10n.localeName,
        );
        final symbol = info.symbol?.value.trim();
        trailingText = symbol == null || symbol.isEmpty
            ? value
            : l10n.tokenAmountWithSymbol(value, symbol);
      case CloseAccountInstructionDraft(:final tokenProgram, :final account):
        program = switch (tokenProgram) {
          TokenProgram.original => l10n.transactionCreationTokenProgram,
          TokenProgram.token2022 => l10n.transactionCreationToken2022,
        };
        title = l10n.transactionCreationCloseAccount;
        trailingText = null;
        subtitle = InstructionAddressLabel(
          address: account.value,
          avatar: CloseAccountAvatar(
            account: account,
            tokenOwners: ref.watch(draftTokenOwnersViewModelProvider),
          ),
        );
      case CreateIdempotentInstructionDraft(
        :final wallet,
        :final mint,
        :final tokenProgram,
      ):
        program = l10n.transactionCreationAssociatedTokenProgram;
        title = l10n.transactionCreationCreateIdempotent;
        trailingText = null;
        final info =
            ref
                .watch(createIdempotentMintViewModelProvider(mint))
                .value
                ?.info ??
            const TokenDisplayInfo();
        final firstAddress = InstructionAddressLabel(
          address: wallet,
          semanticsLabel: l10n.transactionCreationWalletAddress(
            wallet.toBase58(),
          ),
        );
        final secondAddress = InstructionAddressLabel(
          address: mint.value,
          avatar: TokenAvatar(info),
          semanticsLabel: l10n.transactionCreationMintAddress(
            mint.value.toBase58(),
          ),
        );
        final associated = ref.watch(
          createIdempotentAssociatedTokenAccountViewModelProvider(
            wallet: wallet,
            mint: mint,
            tokenProgram: tokenProgram,
          ),
        );
        final associatedAddress = switch (associated) {
          AsyncData(:final value) => InstructionAddressLabel(
            address: value.value,
            avatar: TokenAccountAvatar(owner: wallet, info: info),
            semanticsLabel: l10n.transactionCreationAssociatedTokenAddress(
              value.value.toBase58(),
            ),
          ),
          AsyncLoading() => const SizedBox.shrink(),
          AsyncError() => Icon(
            Icons.error_outline,
            size: 16,
            color: theme.colorScheme.error,
            semanticLabel: l10n.createIdempotentInstructionDerivationError,
          ),
        };
        subtitle = addresses(firstAddress, secondAddress, associatedAddress);
      case MplCoreTransferV1InstructionDraft(:final asset, :final newOwner):
        title = l10n.transactionCreationMplCoreTransferV1;
        program = l10n.transactionCreationMplCoreProgram;
        final info = ref.watch(mplCoreTransferV1AssetViewModelProvider(asset));
        trailingText = info?.symbol;
        subtitle = addresses(
          InstructionAddressLabel(
            address: asset.value,
            avatar: NftAvatar(info?.nft),
          ),
          InstructionAddressLabel(address: newOwner),
        );
      case MemoInstructionDraft(:final memo):
        title = l10n.transactionCreationMemo;
        program = l10n.transactionCreationMemoProgram;
        trailingText = null;
        subtitle = Text(
          memo.value.replaceAll(RegExp(r'[\r\n]+'), ' ').trim(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
    }
    final removeButton = IconButton(
      tooltip: l10n.transactionCreationRemoveInstruction,
      icon: const Icon(Icons.delete_outline),
      onPressed: () {
        final messenger = ScaffoldMessenger.of(context);
        final undo = model.remove(index);
        messenger.showSnackBar(
          SnackBar(
            content: Text(l10n.transactionCreationInstructionRemoved),
            persist: false,
            action: SnackBarAction(
              label: l10n.transactionCreationUndoRemoval,
              onPressed: undo,
            ),
          ),
        );
      },
    );
    final tile = Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 4),
        horizontalTitleGap: 8,
        title: LayoutBuilder(
          builder: (context, constraints) {
            return Row(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth * 0.7,
                  ),
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Flexible(
                  child: Text(
                    program,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            );
          },
        ),
        subtitle: subtitle,
        onTap: switch (instruction) {
          TransferSolInstructionDraft() => () {
            TransferSolInstructionEditRoute(index: index).push<void>(context);
          },
          TransferCheckedInstructionDraft(:final mint) => () {
            if (ref.read(draftNftsViewModelProvider).containsKey(mint)) {
              NftSendRoute(
                assetId: mint.value.toBase58(),
                index: index,
              ).push<void>(context);
            } else {
              TransferCheckedInstructionEditRoute(index: index)
                  .push<void>(context);
            }
          },
          MplCoreTransferV1InstructionDraft() => () {
            MplCoreTransferV1InstructionEditRoute(index: index)
                .push<void>(context);
          },
          BurnCheckedInstructionDraft() => () {
            final owners = ref.read(draftTokenOwnersViewModelProvider);
            showDialog<void>(
              context: context,
              builder: (context) => TransactionReviewInstructionDialog(
                index: null,
                instruction: instruction,
                tokenOwners: owners,
              ),
            );
          },
          CloseAccountInstructionDraft() => () {
            CloseAccountInstructionEditRoute(index: index).push<void>(context);
          },
          MemoInstructionDraft() => () {
            MemoInstructionEditRoute(index: index).push<void>(context);
          },
          CreateIdempotentInstructionDraft() => () {
            CreateIdempotentInstructionEditRoute(index: index)
                .push<void>(context);
          },
        },
        trailing: LayoutBuilder(
          builder: (context, constraints) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                if (trailingText != null)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth * 0.45,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        trailingText,
                        maxLines: 1,
                      ),
                    ),
                  ),
                removeButton,
              ],
            );
          },
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Listener(
        onPointerDown: reorderable
            ? (event) {
                if (event.buttons != kPrimaryButton) return;
                final list = SliverReorderableList.maybeOf(context);
                if (list == null) return;
                final recognizer = event.kind == PointerDeviceKind.mouse
                    ? ImmediateMultiDragGestureRecognizer(debugOwner: this)
                    : DelayedMultiDragGestureRecognizer(debugOwner: this);
                recognizer.gestureSettings = MediaQuery.maybeGestureSettingsOf(
                  context,
                );
                list.startItemDragReorder(
                  index: index,
                  event: event,
                  recognizer: recognizer,
                );
              }
            : null,
        child: tile,
      ),
    );
  }
}
