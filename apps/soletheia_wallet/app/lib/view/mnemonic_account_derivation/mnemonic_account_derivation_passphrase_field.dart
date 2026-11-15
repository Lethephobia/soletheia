import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'mnemonic_account_derivation_view_model.dart';

class MnemonicAccountDerivationPassphraseField extends ConsumerWidget {
  const MnemonicAccountDerivationPassphraseField({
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
    return TextFormField(
      initialValue: form.passphrase,
      enabled: !form.isFormLocked,
      keyboardType: TextInputType.visiblePassword,
      autocorrect: false,
      enableSuggestions: false,
      obscureText: true,
      onChanged: viewModel.setPassphrase,
      decoration: InputDecoration(
        labelText: l10n.mnemonicAccountDerivationPassphraseLabel,
      ),
    );
  }
}
