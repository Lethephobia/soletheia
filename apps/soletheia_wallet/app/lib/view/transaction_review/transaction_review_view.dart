import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../transaction/transaction_draft_layout.dart';
import 'transaction_review_account_tile.dart';
import 'transaction_review_accounts_view_model.dart';
import 'transaction_review_instruction_tile.dart';
import 'transaction_review_summary.dart';
import 'transaction_review_view_model.dart';
import 'transaction_review_view_state.dart';

class TransactionReviewView extends ConsumerStatefulWidget {
  const TransactionReviewView({super.key});

  @override
  ConsumerState<TransactionReviewView> createState() {
    return _TransactionReviewViewState();
  }
}

class _TransactionReviewViewState extends ConsumerState<TransactionReviewView> {
  // Retain the reviewed result during the reverse route transition.
  late final TransactionReviewViewState value = ref
      .read(transactionReviewViewModelProvider)
      .requireValue!;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accounts = ref.watch(
      transactionReviewAccountsViewModelProvider(value.review),
    );
    final theme = Theme.of(context);
    final heading = theme.textTheme.titleSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final signAndSend = FilledButton(
      onPressed: null,
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        textStyle: theme.textTheme.titleMedium,
        visualDensity: VisualDensity.standard,
      ),
      child: Text(l10n.transactionReviewSignAndSend),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.transactionReviewTitle)),
      body: SafeArea(
        top: false,
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final layout = TransactionDraftLayout(constraints);
              final instructions = value.review.draft.instructions;
              final tokenOwners = value.tokenOwners;
              final summary = TransactionReviewSummary(
                review: value.review,
                cluster: value.cluster,
                action: layout.split ? signAndSend : null,
              );
              final list = ListView(
                primary: false,
                padding: layout.instructionsPadding,
                children: [
                  Text(
                    l10n.transactionCreationInstructions,
                    style: heading,
                  ),
                  for (final (index, instruction) in instructions.indexed) ...[
                    const SizedBox(height: 8),
                    TransactionReviewInstructionTile(
                      index: index,
                      instruction: instruction,
                      tokenOwners: tokenOwners,
                    ),
                  ],
                  const SizedBox(height: 24),
                  Text(l10n.transactionReviewAccounts, style: heading),
                  for (final (position, item) in accounts.indexed) ...[
                    SizedBox(height: position == 0 ? 8 : 2),
                    TransactionReviewAccountTile(
                      row: item,
                      isFirst: position == 0,
                      isLast: position == accounts.length - 1,
                    ),
                  ],
                  if (!layout.split) ...[const SizedBox(height: 24), summary],
                ],
              );
              if (!layout.split) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(child: list),
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        top: 8,
                        end: layout.horizontalInset,
                        bottom: layout.verticalInset,
                      ),
                      child: signAndSend,
                    ),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: list),
                  SizedBox(
                    width: layout.summaryPaneWidth,
                    child: SingleChildScrollView(
                      primary: false,
                      padding: layout.summaryPadding,
                      child: Material(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: summary,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
