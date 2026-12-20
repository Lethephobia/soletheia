import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/root.dart';
import '../../transaction/create_idempotent_associated_token_account_view_model.dart';
import 'transaction_creation_view_model.dart';
import 'transfer_checked_symbol_view_model.dart';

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
    final (
      program,
      title,
      firstAddress,
      secondAddress,
      amount,
    ) = switch (instruction) {
      TransferSolInstructionDraft(
        :final source,
        :final destination,
        :final amount,
      ) =>
        (
          l10n.transactionCreationSystemProgram,
          l10n.transactionCreationTransferSol,
          source.toBase58(),
          destination.toBase58(),
          switch (amount) {
            FixedTransferSolAmount(:final lamports) =>
              l10n.tokenAmountWithSymbol(
                formatDecimal(
                  lamports.toSol().toDecimalString(),
                  l10n.localeName,
                ),
                l10n.tokenSolUnit,
              ),
            MaxTransferSolAmount() => l10n.transactionCreationMaxAmount,
          },
        ),
      TransferCheckedInstructionDraft(
        :final source,
        :final destination,
        :final amount,
        :final decimals,
        :final tokenProgram,
      ) =>
        (
          switch (tokenProgram) {
            TokenProgram.original => l10n.transactionCreationTokenProgram,
            TokenProgram.token2022 => l10n.transactionCreationToken2022,
          },
          l10n.transactionCreationTransferChecked,
          source.value.toBase58(),
          destination.value.toBase58(),
          formatDecimal(amount.toDecimalString(decimals), l10n.localeName),
        ),
      CreateIdempotentInstructionDraft(:final wallet, :final mint) => (
        l10n.transactionCreationAssociatedTokenProgram,
        l10n.transactionCreationCreateIdempotent,
        wallet.toBase58(),
        mint.value.toBase58(),
        null,
      ),
    };
    final symbol = switch (instruction) {
      TransferCheckedInstructionDraft(:final mint) =>
        ref.watch(transferCheckedSymbolViewModelProvider(mint))?.value.trim(),
      _ => null,
    };
    final associatedAddress = switch (instruction) {
      CreateIdempotentInstructionDraft(
        :final wallet,
        :final mint,
        :final tokenProgram,
      ) =>
        ref.watch(
          createIdempotentAssociatedTokenAccountViewModelProvider(
            wallet: wallet,
            mint: mint,
            tokenProgram: tokenProgram,
          ),
        ),
      _ => null,
    };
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
        subtitle: Row(
          spacing: 4,
          children: [
            Expanded(
              child: Text(
                firstAddress,
                semanticsLabel: associatedAddress == null
                    ? null
                    : l10n.transactionCreationWalletAddress(firstAddress),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (associatedAddress != null)
              const Icon(Icons.add, size: 16)
            else
              const Icon(Icons.arrow_forward, size: 16),
            Expanded(
              child: Text(
                secondAddress,
                semanticsLabel: associatedAddress == null
                    ? null
                    : l10n.transactionCreationMintAddress(secondAddress),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (associatedAddress != null) ...[
              const Icon(Icons.arrow_forward, size: 16),
              Expanded(
                child: switch (associatedAddress) {
                  AsyncData(:final value) => Text(
                    value.value.toBase58(),
                    semanticsLabel: l10n
                        .transactionCreationAssociatedTokenAddress(
                          value.value.toBase58(),
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  AsyncLoading() => const SizedBox.shrink(),
                  AsyncError() => Icon(
                    Icons.error_outline,
                    size: 16,
                    color: theme.colorScheme.error,
                    semanticLabel:
                        l10n.createIdempotentInstructionDerivationError,
                  ),
                },
              ),
            ],
          ],
        ),
        onTap: switch (instruction) {
          TransferSolInstructionDraft() => () {
            TransferSolInstructionEditRoute(index: index).push<void>(context);
          },
          TransferCheckedInstructionDraft() => () {
            TransferCheckedInstructionEditRoute(index: index)
                .push<void>(context);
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
                if (amount != null)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth * 0.45,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        symbol == null || symbol.isEmpty
                            ? amount
                            : l10n.tokenAmountWithSymbol(amount, symbol),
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
