import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/transaction_history.dart';
import '../../transaction/transaction_draft_layout.dart';
import '../transaction_history/transaction_history_view_model.dart';
import 'transaction_review_account_tile.dart';
import 'transaction_review_accounts_view_model.dart';
import 'transaction_review_burn_dialog.dart';
import 'transaction_review_instruction_tile.dart';
import 'transaction_review_submission_progress.dart';
import 'transaction_review_submission_view_model.dart';
import 'transaction_review_summary.dart';
import 'transaction_review_view_model.dart';
import 'transaction_review_view_state.dart';
import 'transaction_submission_failure_dialog.dart';

class TransactionReviewView extends ConsumerStatefulWidget {
  const TransactionReviewView({super.key});

  @override
  ConsumerState<TransactionReviewView> createState() {
    return _TransactionReviewViewState();
  }
}

class _TransactionReviewViewState extends ConsumerState<TransactionReviewView> {
  // Retain the reviewed result during the reverse route transition.
  TransactionReviewViewState? _lastReview;
  bool _leaving = false;

  void _viewHistory() {
    if (_leaving) return;
    _leaving = true;
    const TransactionHistoryRoute().go(context);
  }

  @override
  Widget build(BuildContext context) {
    final current = ref.watch(transactionReviewViewModelProvider).value;
    if (current != null) _lastReview = current;
    final value = _lastReview;
    if (value == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    ref.listen(transactionReviewViewModelProvider, (previous, next) async {
      final updated = next.value;
      if (previous?.value?.submission.isLoading != true ||
          updated == null ||
          updated.submission.isLoading ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      if (updated.submission.error case TransactionSubmitReviewFailed(
        :final cause,
      )) {
        Navigator.of(context).pop(cause);
        return;
      }
      final dialog = switch (updated.submission) {
        AsyncData(value: TransactionReviewRequired()) => AlertDialog(
          scrollable: true,
          title: Text(l10n.transactionReviewChanged),
          content: Text(l10n.transactionReviewChangedMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
              child: Text(l10n.transactionReviewClose),
            ),
          ],
        ),
        AsyncError(:final error) => TransactionSubmissionFailureDialog(
          error: error,
          unknown: updated.submissionLocked,
        ),
        _ => null,
      };
      if (dialog == null) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: !updated.submissionLocked,
        builder: (_) => dialog,
      );
      if (context.mounted && updated.submissionLocked) {
        _viewHistory();
      }
    });
    final locked = value.submissionLocked;
    final submitted = switch (value.submission.value) {
      final SubmittedTransaction transaction => transaction,
      _ => null,
    };
    final tracking = submitted == null
        ? null
        : ref.watch(
            transactionReviewSubmissionViewModelProvider(
              value.query,
              submitted,
            ),
          );
    final status = tracking?.value;
    final expired = status is ExpiredTransactionSubmission;
    final confirmation = switch (status) {
      ConfirmedTransactionSubmission(:final confirmation) ||
      FinalizedTransactionSubmission(:final confirmation) => confirmation,
      _ => null,
    };
    if (submitted != null &&
        confirmation != null &&
        !_leaving &&
        ModalRoute.isCurrentOf(context) == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _leaving || ModalRoute.of(context)?.isCurrent != true) {
          return;
        }
        _leaving = true;
        ref
            .read(transactionHistoryViewModelProvider().notifier)
            .recordSubmission(submitted.signature, confirmation);
        TransactionDetailRoute(signature: submitted.signature.toBase58())
            .go(context);
      });
    }
    final canOpenDialogs = !locked || expired;
    final waiting = submitted != null && !expired && confirmation == null;
    final accounts = ref.watch(
      transactionReviewAccountsViewModelProvider(value.review),
    );
    final theme = Theme.of(context);
    final heading = theme.textTheme.titleSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final Widget action;
    if (submitted != null || value.submission.isLoading) {
      action = TransactionReviewSubmissionProgress(
        status: submitted == null
            ? null
            : status ?? const TransactionSubmissionStatus.pending(),
        onViewHistory: expired || tracking?.hasError == true
            ? _viewHistory
            : null,
      );
    } else {
      action = FilledButton(
        onPressed: locked || current == null
            ? null
            : () => ref
                  .read(transactionReviewViewModelProvider.notifier)
                  .submit(
                    confirmBurn: (burns) async {
                      final approved = await showDialog<bool>(
                        context: context,
                        builder: (context) =>
                            TransactionReviewBurnDialog(burns: burns),
                      );
                      return approved == true &&
                          context.mounted &&
                          ModalRoute.of(context)?.isCurrent == true;
                    },
                  ),
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          textStyle: theme.textTheme.titleMedium,
          visualDensity: VisualDensity.standard,
        ),
        child: Text(l10n.transactionReviewSignAndSend),
      );
    }
    return PopScope<TransactionReviewerException>(
      canPop: !locked,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: !locked,
          title: Text(
            submitted == null
                ? l10n.transactionReviewTitle
                : l10n.transactionSubmissionTitle,
          ),
          bottom: value.submission.isLoading || waiting
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(4),
                  child: LinearProgressIndicator(
                    semanticsLabel: waiting
                        ? l10n.transactionSubmissionPending
                        : l10n.transactionReviewSubmitting,
                  ),
                )
              : null,
        ),
        body: SafeArea(
          top: false,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final layout = TransactionDraftLayout(constraints);
                final instructions = value.review.draft.instructions;
                final tokenOwners = value.tokenOwners;
                final summary = TransactionReviewSummary(
                  review: value.review,
                  cluster: value.query.cluster,
                  canOpenLogs: canOpenDialogs,
                  signature: submitted?.signature,
                  action: layout.split ? action : null,
                );
                final list = ListView(
                  primary: false,
                  padding: layout.instructionsPadding,
                  children: [
                    Text(
                      l10n.transactionCreationInstructions,
                      style: heading,
                    ),
                    for (final (index, instruction)
                        in instructions.indexed) ...[
                      SizedBox(height: index == 0 ? 8 : 2),
                      TransactionReviewInstructionTile(
                        enabled: canOpenDialogs,
                        index: index,
                        isLast: index == instructions.length - 1,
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
                    if (!layout.split) ...[
                      const SizedBox(height: 24),
                      summary,
                    ],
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
                          start: layout.horizontalInset,
                          end: layout.horizontalInset,
                          bottom: layout.verticalInset,
                        ),
                        child: action,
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
      ),
    );
  }
}
