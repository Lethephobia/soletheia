import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../theme.dart';
import 'mnemonic_wallet_account_derivation_view_model.dart';

class MnemonicWalletAccountDerivationPathField extends ConsumerWidget {
  const MnemonicWalletAccountDerivationPathField({
    super.key,
    required this.mnemonicId,
  });

  final String mnemonicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(
      mnemonicWalletAccountDerivationViewModelProvider(mnemonicId),
    );
    final viewModel = ref.read(
      mnemonicWalletAccountDerivationViewModelProvider(mnemonicId).notifier,
    );
    final l10n = AppLocalizations.of(context);
    final field = Autocomplete<String>(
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
            labelText: l10n.mnemonicWalletAccountDerivationPathLabel,
            helperText: l10n.walletAccountFormRequiredHelper,
            errorText: form.pathError != null
                ? l10n.mnemonicWalletAccountDerivationInvalidPath
                : null,
          ),
        );
      },
    );
    return Theme(data: AppTheme.autocomplete(context), child: field);
  }
}
