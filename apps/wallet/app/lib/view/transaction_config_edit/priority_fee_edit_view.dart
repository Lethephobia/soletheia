import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'priority_fee_edit_view_model.dart';
import 'transaction_config_dialog.dart';
import 'transaction_optional_value_field.dart';

class PriorityFeeEditView extends ConsumerWidget {
  const PriorityFeeEditView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = priorityFeeEditViewModelProvider;
    final form = ref.watch(provider);
    final model = ref.read(provider.notifier);
    final l10n = AppLocalizations.of(context);
    return TransactionConfigDialog(
      title: l10n.transactionConfigEditPriorityFeeTitle,
      hasChanges: form?.hasChanges ?? false,
      onSave: form == null ? null : model.save,
      child: form == null
          ? const Center(child: CircularProgressIndicator())
          : TransactionOptionalValueField(
              label: l10n.transactionConfigEditPriorityFee,
              value: form.value,
              onChanged: model.edit,
              errorText: form.invalid
                  ? l10n.transactionConfigEditInvalidFee
                  : null,
            ),
    );
  }
}
