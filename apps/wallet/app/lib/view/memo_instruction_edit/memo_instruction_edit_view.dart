import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../form.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../transaction/instruction_dialog_title.dart';
import 'memo_instruction_edit_view_model.dart';

class MemoInstructionEditView extends ConsumerWidget {
  const MemoInstructionEditView({super.key, this.index});

  final int? index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = memoInstructionEditViewModelProvider(index);
    final form = ref.watch(provider);
    final model = ref.read(provider.notifier);
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final title = InstructionDialogTitle(
      title: l10n.memoInstructionEditTitle,
      index: index,
      program: l10n.transactionCreationMemoProgram,
    );
    final submit = TextButton(
      onPressed: form == null
          ? null
          : () {
              if (model.save()) Navigator.of(context).pop();
            },
      child: Text(
        index == null ? l10n.memoInstructionAdd : l10n.memoInstructionSave,
      ),
    );
    final content = form == null
        ? Text(l10n.memoInstructionUnavailable)
        : TextFormField(
            initialValue: form.message,
            autofocus: true,
            keyboardType: TextInputType.multiline,
            minLines: 3,
            maxLines: 8,
            onChanged: model.editMessage,
            decoration: InputDecoration(
              alignLabelWithHint: true,
              labelText: l10n.memoInstructionMessage,
              helperText: l10n.memoInstructionMessageHint,
              helperMaxLines: 3,
              errorText: form.invalidMessage
                  ? l10n.memoInstructionMessageRequired
                  : null,
            ),
          );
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
