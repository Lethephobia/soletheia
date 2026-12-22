import 'package:application/mnemonic.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../secret_export.dart';

class MnemonicExportDialog extends StatelessWidget {
  const MnemonicExportDialog({super.key, required this.mnemonic});

  static const _spacing = 8.0;

  final Mnemonic mnemonic;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SecretExportDialog(
      title: l10n.mnemonicExportTitle,
      showLabel: l10n.mnemonicExportShow,
      hideLabel: l10n.mnemonicExportHide,
      copySuccess: l10n.mnemonicCopySuccess,
      copyFailure: l10n.mnemonicCopyFailure,
      copyText: mnemonic.words.join(' '),
      contentBuilder: (visible) => Wrap(
        spacing: _spacing,
        runSpacing: _spacing,
        children: [
          for (final (index, word) in mnemonic.words.indexed)
            Chip(
              visualDensity: VisualDensity.standard,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              label: Text('${index + 1}. ${visible ? word : '••••••'}'),
            ),
        ],
      ),
    );
  }
}
