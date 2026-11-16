import 'package:application/application.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../routing.dart';
import '../secret_export/secret_export_menu_button.dart';
import 'private_key_export_dialog.dart';
import 'account_row_view_model.dart';

class AccountRowMenu extends ConsumerWidget {
  const AccountRowMenu({
    super.key,
    required this.account,
    required this.tileBuilder,
  });
  static const _deleteDialogMaxWidth = 480.0;
  final Account account;
  final Widget Function(Widget menuButton, {required bool suppressHover})
  tileBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final address = base58.encode(account.address.bytes);
    final provider = accountRowViewModelProvider(account.address);
    final deleting = ref.watch(provider);
    return SecretExportMenuButton<String>(
      key: ValueKey(address),
      contextMenuRegionBuilder: tileBuilder,
      label: l10n.accountRowExportPrivateKey,
      dialogBuilder: (context, value) => PrivateKeyExportDialog(value: value),
      export: deleting
          ? null
          : () async {
              final key = await ref
                  .read(privateKeyExporterProvider)
                  .export(account.address);
              return key.base58;
            },
      additionalItems: [
        (
          icon: Icons.content_copy,
          label: l10n.accountRowCopyAddress,
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: address));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.accountAddressCopied)),
              );
            }
          },
        ),
        (
          icon: Icons.delete_outline,
          label: l10n.accountRowDeleteLabel,
          onPressed: deleting
              ? null
              : () async {
                  if (await _confirmDeletion(context, address) != true ||
                      !context.mounted) {
                    return;
                  }
                  final messenger = ScaffoldMessenger.of(context);
                  final router = ref.read(routerProvider);
                  final initialUri = router.state.uri;
                  final mnemonicId = account.mnemonicDerivation?.mnemonicId;
                  try {
                    final result = await ref
                        .read(provider.notifier)
                        .deleteAccount(mnemonicId);
                    if (result.empty) {
                      router.refresh();
                    } else if (result.removedGroup &&
                        router.state.uri == initialUri) {
                      router.pop();
                    }
                    if (messenger.mounted) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(l10n.accountDeleted)),
                      );
                    }
                  } on Exception {
                    if (messenger.mounted) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(l10n.accountDeletionFailure)),
                      );
                    }
                  }
                },
        ),
      ],
    );
  }

  Future<bool?> _confirmDeletion(BuildContext context, String address) {
    final l10n = AppLocalizations.of(context);
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          constraints: const BoxConstraints(maxWidth: _deleteDialogMaxWidth),
          title: Text(l10n.accountDeletionTitle),
          content: Text(l10n.accountDeletionConfirmation(address)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                MaterialLocalizations.of(dialogContext).cancelButtonLabel,
              ),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(dialogContext).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.accountDeletionConfirmLabel),
            ),
          ],
        );
      },
    );
  }
}
