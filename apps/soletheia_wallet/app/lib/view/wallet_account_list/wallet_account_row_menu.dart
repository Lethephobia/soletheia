import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing.dart';
import '../../secret_export.dart';
import 'private_key_export_dialog.dart';
import 'wallet_account_row_view_model.dart';

class WalletAccountRowMenu extends ConsumerWidget {
  const WalletAccountRowMenu({
    super.key,
    required this.walletAccount,
    required this.tileBuilder,
  });
  static const _deleteDialogMaxWidth = 480.0;
  final WalletAccount walletAccount;
  final Widget Function(Widget menuButton, {required bool suppressHover})
  tileBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final address = walletAccount.address.toBase58();
    final provider = walletAccountRowViewModelProvider(walletAccount.address);
    final deleting = ref.watch(provider);
    return SecretExportMenuButton<PrivateKey>(
      key: ValueKey(address),
      contextMenuRegionBuilder: tileBuilder,
      label: l10n.walletAccountRowExportPrivateKey,
      dialogBuilder: (context, privateKey) {
        return PrivateKeyExportDialog(
          address: walletAccount.address,
          privateKey: privateKey,
        );
      },
      export: deleting ? null : ref.read(provider.notifier).exportPrivateKey,
      additionalItems: [
        (
          icon: Icons.content_copy,
          label: l10n.walletAccountRowCopyAddress,
          onPressed: () async {
            await ref.read(provider.notifier).copyAddress();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.accountAddressCopied)),
              );
            }
          },
        ),
        (
          icon: Icons.delete_outline,
          label: l10n.walletAccountRowDeleteLabel,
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
                  final mnemonicId =
                      walletAccount.mnemonicDerivation?.mnemonicId;
                  try {
                    final result = await ref
                        .read(provider.notifier)
                        .deleteWalletAccount(mnemonicId);
                    if (result.empty) {
                      router.refresh();
                    } else if (result.removedGroup &&
                        router.state.uri == initialUri) {
                      router.pop();
                    }
                    if (messenger.mounted) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(l10n.walletAccountDeleted)),
                      );
                    }
                  } on Exception {
                    if (messenger.mounted) {
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(l10n.walletAccountDeletionFailure),
                        ),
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
          title: Text(l10n.walletAccountDeletionTitle),
          content: Text(l10n.walletAccountDeletionConfirmation(address)),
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
              child: Text(l10n.walletAccountDeletionConfirmLabel),
            ),
          ],
        );
      },
    );
  }
}
