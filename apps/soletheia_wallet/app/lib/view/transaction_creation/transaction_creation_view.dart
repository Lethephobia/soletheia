import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../form.dart';
import '../../l10n.dart';
import '../../routing/root.dart';
import '../../transaction/transaction_draft_layout.dart';
import '../transaction_review.dart';
import 'add_instruction_button.dart';
import 'transaction_creation_settings.dart';
import 'transaction_creation_view_model.dart';
import 'transaction_instruction_draft_tile.dart';

class TransactionCreationView extends ConsumerWidget {
  const TransactionCreationView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Undo applies only until the next change to this draft.
    ref.listen(transactionCreationViewModelProvider, (_, _) {
      ScaffoldMessenger.of(context).removeCurrentSnackBar();
    });
    final reviewModel = ref.read(transactionReviewViewModelProvider.notifier);
    final reviewing = ref.watch(
      transactionReviewViewModelProvider.select((state) => state.isLoading),
    );
    ref.listen(transactionReviewViewModelProvider, (previous, next) async {
      if (previous?.isLoading != true ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      final failure = switch (next) {
        AsyncData(value: _?) =>
          await const TransactionReviewRoute()
              .push<TransactionReviewerException>(context),
        AsyncError(:final error) => error,
        AsyncLoading() || AsyncData(value: null) => null,
      };
      if (failure != null && context.mounted) {
        await showDialog<void>(
          context: context,
          builder: (context) => TransactionReviewFailureDialog(error: failure),
        );
      }
      if (context.mounted) reviewModel.reset();
    });
    final draft = ref.watch(transactionCreationViewModelProvider).value;
    final model = ref.read(transactionCreationViewModelProvider.notifier);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final instructions = draft?.instructions ?? const <InstructionDraft>[];
    final header = Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        l10n.transactionCreationInstructions,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
    final settings = TransactionCreationSettings(
      feePayer: draft?.feePayer,
      config: draft?.config,
    );
    final review = FilledButton.tonal(
      onPressed: instructions.isEmpty || reviewing
          ? null
          : () {
              ScaffoldMessenger.of(context).removeCurrentSnackBar();
              reviewModel.review();
            },
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        textStyle: theme.textTheme.titleMedium,
        visualDensity: VisualDensity.standard,
      ),
      child: Text(l10n.transactionCreationReviewLabel),
    );

    final settingsPane = Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 24,
          children: [
            settings,
            Align(alignment: AlignmentDirectional.centerEnd, child: review),
          ],
        ),
      ),
    );

    return DiscardChangesScope(
      hasChanges:
          instructions.isNotEmpty ||
          (draft != null && draft.config != const TransactionConfigDraft()),
      locked: reviewing,
      child: PopScope<void>(
        canPop: !reviewing,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && reviewing) reviewModel.reset();
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(l10n.transactionCreationTitle),
            leading: reviewing
                ? CloseButton(onPressed: reviewModel.reset)
                : null,
            bottom: reviewing
                ? PreferredSize(
                    preferredSize: const Size.fromHeight(4),
                    child: LinearProgressIndicator(
                      semanticsLabel: l10n.transactionReviewLoading,
                    ),
                  )
                : null,
          ),
          body: ExcludeFocus(
            excluding: reviewing,
            child: AbsorbPointer(
              absorbing: reviewing,
              child: SafeArea(
                top: false,
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(scrollbars: false),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final layout = TransactionDraftLayout(constraints);
                      final list = ReorderableListView.builder(
                        padding: layout.instructionsPadding.resolve(
                          Directionality.of(context),
                        ),
                        header: header,
                        buildDefaultDragHandles: false,
                        itemCount: instructions.length,
                        onReorderItem: model.reorder,
                        itemBuilder: (context, index) {
                          final instruction = instructions[index];
                          return TransactionInstructionDraftTile(
                            key: ObjectKey(instruction),
                            index: index,
                            instruction: instruction,
                            reorderable: instructions.length > 1,
                          );
                        },
                        footer: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 24,
                          children: [
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: AddInstructionButton(
                                enabled: draft != null,
                              ),
                            ),
                            if (!layout.split) settings,
                          ],
                        ),
                      );
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: list),
                                if (layout.split)
                                  SizedBox(
                                    width: layout.summaryPaneWidth,
                                    child: Padding(
                                      padding: layout.summaryPadding,
                                      child: settingsPane,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (!layout.split)
                            Padding(
                              padding: EdgeInsetsDirectional.only(
                                top: 8,
                                end: layout.horizontalInset,
                                bottom: layout.verticalInset,
                              ),
                              child: review,
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
