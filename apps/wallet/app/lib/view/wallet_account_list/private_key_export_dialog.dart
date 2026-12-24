import 'package:application/account.dart';
import 'package:application/wallet_account.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../secret_export.dart';
import 'private_key_file_save_action.dart';

class PrivateKeyExportDialog extends StatelessWidget {
  const PrivateKeyExportDialog({
    super.key,
    required this.address,
    required this.privateKey,
  });

  final AccountAddress address;
  final PrivateKey privateKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SecretExportDialog(
      title: l10n.privateKeyExportTitle,
      showLabel: l10n.privateKeyExportShow,
      hideLabel: l10n.privateKeyExportHide,
      copySuccess: l10n.privateKeyCopySuccess,
      copyFailure: l10n.privateKeyCopyFailure,
      copyText: privateKey.base58,
      contentColor: Theme.of(context).colorScheme.surfaceContainerLowest,
      contentBuilder: (visible) =>
          Text(visible ? privateKey.base58 : '••••••••••••'),
      supportingContent: PrivateKeyFileSaveAction(
        address: address,
        privateKey: privateKey,
      ),
    );
  }
}
