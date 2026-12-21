import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../button_group.dart';
import '../../l10n.dart';
import 'mnemonic_creation_method.dart';
import 'mnemonic_custom_entropy_field.dart';
import 'mnemonic_vanity_pattern_fields.dart';
import 'mnemonic_wallet_account_creation_view_model.dart';

class MnemonicCreationMethodField extends ConsumerWidget {
  const MnemonicCreationMethodField({super.key});

  static const _spacing = 12.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(mnemonicWalletAccountCreationViewModelProvider);
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _spacing,
      children: [
        ConnectedButtonGroup(
          label: l10n.mnemonicWalletAccountCreationModeLabel,
          options: MnemonicCreationMethod.values,
          labelFor: (method) {
            return switch (method) {
              MnemonicCreationMethod.random =>
                l10n.mnemonicWalletAccountCreationRandomMode,
              MnemonicCreationMethod.vanity =>
                l10n.mnemonicWalletAccountCreationVanityMode,
              MnemonicCreationMethod.customEntropy =>
                l10n.mnemonicWalletAccountCreationCustomEntropyMode,
            };
          },
          value: form.method,
          onChanged: form.isFormLocked
              ? null
              : ref
                    .read(
                      mnemonicWalletAccountCreationViewModelProvider.notifier,
                    )
                    .selectMethod,
        ),
        if (form.method == MnemonicCreationMethod.customEntropy)
          const MnemonicCustomEntropyField(),
        if (form.method == MnemonicCreationMethod.vanity)
          if (form.hasBackgroundSearch && !form.isFormLocked)
            Text(l10n.mnemonicWalletAccountCreationSearchInProgress)
          else
            const MnemonicVanityPatternFields(),
      ],
    );
  }
}
