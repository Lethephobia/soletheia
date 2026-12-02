import 'package:application/account.dart';
import 'package:application/wallet_account.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'private_key_export_view_model.dart';

class PrivateKeyFileSaveAction extends ConsumerWidget {
  const PrivateKeyFileSaveAction({
    super.key,
    required this.address,
    required this.privateKey,
  });

  final AccountAddress address;
  final PrivateKey privateKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final saving = ref.watch(privateKeyExportViewModelProvider);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        onPressed: saving
            ? null
            : () async {
                String message;
                try {
                  final saved = await ref
                      .read(privateKeyExportViewModelProvider.notifier)
                      .save(address, privateKey);
                  if (!saved) return;
                  message = l10n.privateKeyFileSaved;
                } on KeypairFileSaverException {
                  message = l10n.privateKeyFileSaveFailure;
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(message)));
                }
              },
        child: Text(l10n.privateKeyFileSaveAction),
      ),
    );
  }
}
