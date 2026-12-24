import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'mnemonic_wallet_account_import_view_model.dart';

class MnemonicWalletAccountImportPassphraseField extends ConsumerWidget {
  const MnemonicWalletAccountImportPassphraseField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(mnemonicWalletAccountImportViewModelProvider);
    final viewModel = ref.read(
      mnemonicWalletAccountImportViewModelProvider.notifier,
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
        labelText: l10n.mnemonicWalletAccountImportPassphraseLabel,
      ),
    );
  }
}
