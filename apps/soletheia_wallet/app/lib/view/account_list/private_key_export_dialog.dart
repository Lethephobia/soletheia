import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../secret_export.dart';

class PrivateKeyExportDialog extends StatelessWidget {
  const PrivateKeyExportDialog({super.key, required this.value});

  final String value;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SecretExportDialog(
      title: l10n.privateKeyExportTitle,
      copySuccess: l10n.privateKeyCopySuccess,
      copyFailure: l10n.privateKeyCopyFailure,
      copyText: value,
      contentColor: Theme.of(context).colorScheme.surfaceContainerLowest,
      content: Text(value),
    );
  }
}
