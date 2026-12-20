import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../form.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import 'add_instruction_button.dart';
import 'transaction_creation_settings.dart';
import 'transaction_creation_view_model.dart';
import 'transaction_instruction_draft_tile.dart';
import 'transfer_checked_review_view_model.dart';

class TransactionCreationView extends ConsumerWidget {
  const TransactionCreationView({super.key});

  static const _singlePaneMaxWidth = 560.0;
  static const _instructionsMaxWidth = 720.0;
  static const _settingsWidth = 360.0;
  static const _paneSpacing = 24.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Undo applies only until the next change to this draft.
    ref.listen(transactionCreationViewModelProvider, (_, _) {
      ScaffoldMessenger.of(context).removeCurrentSnackBar();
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
    final checking =
        ref.watch(transferCheckedReviewViewModelProvider) is AsyncLoading;
    ref.listen(transferCheckedReviewViewModelProvider, (_, next) {
      final message = switch (next) {
        AsyncData(value: final index?) => l10n.transferCheckedReviewInvalid(
          index.value,
        ),
        AsyncData() => l10n.transferCheckedReviewValid,
        AsyncError() => l10n.transferCheckedDerivationFailed,
        null || AsyncLoading() => null,
      };
      if (message == null) return;
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    });
    final review = FilledButton.tonal(
      onPressed:
          checking ||
              instructions.whereType<TransferCheckedInstructionDraft>().isEmpty
          ? null
          : ref.read(transferCheckedReviewViewModelProvider.notifier).review,
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        textStyle: theme.textTheme.titleMedium,
        visualDensity: VisualDensity.standard,
      ),
      child: checking
          ? SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(
                semanticsLabel: l10n.transferCheckedReviewChecking,
              ),
            )
          : Text(l10n.transactionCreationReviewLabel),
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
      locked: false,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.transactionCreationTitle)),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final breakpoint = Bp.fromConstraints(constraints);
              final split = breakpoint.isAtLeast(Bp.expanded);
              final padding = breakpoint == Bp.compact ? 16.0 : 24.0;
              final list = ReorderableListView.builder(
                padding: EdgeInsets.symmetric(vertical: padding),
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
                      child: AddInstructionButton(enabled: draft != null),
                    ),
                    if (!split) settings,
                  ],
                ),
              );
              return Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: padding),
                  child: SizedBox(
                    width: split
                        ? _instructionsMaxWidth + _paneSpacing + _settingsWidth
                        : _singlePaneMaxWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: _paneSpacing,
                            children: [
                              Expanded(child: list),
                              if (split)
                                SizedBox(
                                  width: _settingsWidth,
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: padding,
                                    ),
                                    child: settingsPane,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (!split)
                          Padding(
                            padding: EdgeInsets.only(top: 8, bottom: padding),
                            child: review,
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
