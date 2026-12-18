import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'loaded_accounts_data_size_limit_edit_view_model.dart';
import 'transaction_config_dialog.dart';
import 'transaction_limit_field.dart';

class LoadedAccountsDataSizeLimitEditView extends ConsumerWidget {
  const LoadedAccountsDataSizeLimitEditView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = loadedAccountsDataSizeLimitEditViewModelProvider;
    final form = ref.watch(provider);
    final model = ref.read(provider.notifier);
    final l10n = AppLocalizations.of(context);
    return TransactionConfigDialog(
      title: l10n.transactionConfigEditLoadedAccountsDataSizeLimit,
      hasChanges: form?.hasChanges ?? false,
      onSave: form == null ? null : model.save,
      child: form == null
          ? const Center(child: CircularProgressIndicator())
          : TransactionLimitField(
              mode: form.mode,
              onModeChanged: model.selectMode,
              valueLabel: l10n.transactionConfigEditBytes,
              value: form.value,
              onChanged: model.edit,
              maximum: formatDecimal(
                LoadedAccountsDataSizeLimit.maximum.value.toString(),
                l10n.localeName,
              ),
              invalid: form.invalid,
            ),
    );
  }
}
