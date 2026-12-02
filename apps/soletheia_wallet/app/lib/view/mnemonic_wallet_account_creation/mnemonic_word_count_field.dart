import 'package:application/mnemonic.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'creation_choice_group.dart';
import 'mnemonic_wallet_account_creation_view_model.dart';

class MnemonicWordCountField extends ConsumerWidget {
  const MnemonicWordCountField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(mnemonicWalletAccountCreationViewModelProvider);
    final label = AppLocalizations.of(context)
        .mnemonicWalletAccountCreationWordCountLabel;
    return CreationChoiceGroup(
      label: label,
      options: MnemonicWordCount.values,
      labelFor: (count) => '${count.words}',
      value: form.wordCount,
      onChanged: form.isFormLocked
          ? null
          : ref
                .read(mnemonicWalletAccountCreationViewModelProvider.notifier)
                .selectWordCount,
    );
  }
}
