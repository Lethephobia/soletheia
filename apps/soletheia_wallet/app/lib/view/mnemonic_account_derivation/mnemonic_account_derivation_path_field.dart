import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'mnemonic_account_derivation_view_model.dart';

class MnemonicAccountDerivationPathField extends ConsumerWidget {
  const MnemonicAccountDerivationPathField({
    super.key,
    required this.mnemonicId,
  });

  final String mnemonicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(
      mnemonicAccountDerivationViewModelProvider(mnemonicId),
    );
    final viewModel = ref.read(
      mnemonicAccountDerivationViewModelProvider(mnemonicId).notifier,
    );
    final l10n = AppLocalizations.of(context);
    return Autocomplete<String>(
      initialValue: TextEditingValue(text: form.path),
      optionsBuilder: (value) {
        if (form.isFormLocked) return const [];
        final prefix = value.text.replaceAll("'", '');
        if (form.suggestedPaths.any(
          (path) => path.replaceAll("'", '') == prefix,
        )) {
          return form.suggestedPaths;
        }
        return form.suggestedPaths.where(
          (path) => path.replaceAll("'", '').startsWith(prefix),
        );
      },
      onSelected: viewModel.setPath,
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          enabled: !form.isFormLocked,
          keyboardType: TextInputType.visiblePassword,
          autocorrect: false,
          enableSuggestions: false,
          onChanged: viewModel.setPath,
          onFieldSubmitted: (_) => onFieldSubmitted(),
          decoration: InputDecoration(
            labelText: l10n.mnemonicAccountDerivationPathLabel,
            helperText: l10n.accountFormRequiredHelper,
            errorText: form.pathError != null
                ? l10n.mnemonicAccountDerivationInvalidPath
                : null,
          ),
        );
      },
    );
  }
}
