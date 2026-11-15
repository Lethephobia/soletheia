import 'package:application/account.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../routing.dart';
import 'account_detail_hero.dart';
import 'private_key_export_dialog.dart';
import '../secret_export/secret_export_menu_button.dart';
import 'account_deletion_status.dart';
import 'account_detail_view_model.dart';

class AccountDetailView extends ConsumerWidget {
  static const _deleteDialogMaxWidth = 480.0;

  static const _paneRadius = BorderRadius.all(Radius.circular(16));

  const AccountDetailView({super.key, required this.address, this.mnemonicId});

  final String address;
  final String? mnemonicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final accounts = ref.watch(accountsProvider);
    final provider = accountDetailViewModelProvider(address);
    final deleting = ref.watch(provider) == AccountDeletionStatus.deleting;
    final account = accounts.asData?.value.where((item) {
      if (base58.encode(item.address.bytes) != address) return false;
      final derivation = item.mnemonicDerivation;
      return mnemonicId == null ||
          derivation != null &&
              base58.encode(derivation.mnemonicId.bytes) == mnemonicId;
    }).firstOrNull;
    ref.listen(provider, (_, status) {
      if (status == AccountDeletionStatus.failed) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.accountDeletionFailure)));
      } else if (status == AccountDeletionStatus.deleted ||
          status == AccountDeletionStatus.emptied) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.accountDeleted)));
        if (status == AccountDeletionStatus.emptied) {
          ref.read(routerProvider).refresh();
        } else if (ModalRoute.of(context)?.isCurrent == true) {
          Navigator.pop(context);
        }
      }
    });
    final isTwoPane = Bp.of(context).isAtLeast(Bp.expanded);
    final surface = Theme.of(context).colorScheme.surfaceContainer;
    final appBar = AppBar(
      backgroundColor: surface,
      title: Text(address, maxLines: 1, overflow: TextOverflow.ellipsis),
      actions: [
        SecretExportMenuButton<String>(
          key: ValueKey(address),
          label: l10n.accountDetailExportPrivateKey,
          dialogBuilder: (context, value) =>
              PrivateKeyExportDialog(value: value),
          export: account == null || deleting
              ? null
              : () async {
                  final key = await ref
                      .read(privateKeyExporterProvider)
                      .export(account.address);
                  return key.base58;
                },
          additionalItems: [
            MenuItemButton(
              leadingIcon: const Icon(Icons.delete_outline),
              onPressed: account == null || deleting
                  ? null
                  : () async {
                      final confirmed = await _confirmDeletion(context);
                      if (confirmed == true && context.mounted) {
                        await ref
                            .read(provider.notifier)
                            .deleteAccount(account.address);
                      }
                    },
              child: Text(l10n.accountDetailDeleteLabel),
            ),
          ],
        ),
      ],
    );
    final body = switch (accounts) {
      AsyncData() => _buildDetails(context, account, isTwoPane),
      AsyncError() => Center(
        heightFactor: isTwoPane ? 1 : null,
        child: Text(l10n.accountsLoadFailure),
      ),
      AsyncLoading() => Center(
        heightFactor: isTwoPane ? 1 : null,
        child: const CircularProgressIndicator(),
      ),
    };
    if (!isTwoPane) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: AccountDetailHero(
          address: address,
          child: Material(
            color: surface,
            child: Column(
              children: [
                SizedBox(
                  height:
                      AppBar.preferredHeightFor(context, appBar.preferredSize) +
                      MediaQuery.paddingOf(context).top,
                  child: appBar,
                ),
                Expanded(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    child: SafeArea(child: AccountPaneBody(child: body)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Material(
            color: surface,
            borderRadius: _paneRadius,
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: AppBar.preferredHeightFor(
                    context,
                    appBar.preferredSize,
                  ),
                  child: appBar,
                ),
                Flexible(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool?> _confirmDeletion(BuildContext context) {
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

  Widget _buildDetails(BuildContext context, Account? account, bool isTwoPane) {
    final l10n = AppLocalizations.of(context);
    if (account == null) {
      return Center(
        heightFactor: isTwoPane ? 1 : null,
        child: Text(l10n.accountDetailNotFound),
      );
    }
    return ListView(
      shrinkWrap: isTwoPane,
      primary: isTwoPane ? false : null,
      children: [
        ListTile(
          title: Text(l10n.accountDetailAddress),
          subtitle: SelectionArea(
            child: Text.rich(
              TextSpan(
                text: address,
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: IconButton(
                      tooltip: l10n.accountDetailCopyAddress,
                      icon: const Icon(Icons.content_copy),
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: address));
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context)
                          ..removeCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(content: Text(l10n.accountAddressCopied)),
                          );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (account.mnemonicDerivation case final derivation?)
          ListTile(
            title: Text(l10n.accountDetailDerivationPath),
            subtitle: Text(derivation.derivationPath.value),
          ),
      ],
    );
  }
}
