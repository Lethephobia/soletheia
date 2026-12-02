import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'mnemonic_wallet_account_derivation_view_model.dart';

class MnemonicWalletAccountDerivationPassphraseField extends ConsumerWidget {
  const MnemonicWalletAccountDerivationPassphraseField({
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
    return TextFormField(
      initialValue: form.passphrase,
      enabled: !form.isFormLocked,
      keyboardType: TextInputType.visiblePassword,
      autocorrect: false,
      enableSuggestions: false,
      obscureText: true,
      onChanged: viewModel.setPassphrase,
      decoration: InputDecoration(
        labelText: l10n.mnemonicWalletAccountDerivationPassphraseLabel,
      ),
    );
  }
}
