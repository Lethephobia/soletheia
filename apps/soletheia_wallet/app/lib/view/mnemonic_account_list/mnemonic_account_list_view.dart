import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../mnemonic.dart';
import '../../responsive.dart';
import '../../routing/root.dart';
import '../account_list/account_list_view_model.dart';
import '../secret_export/secret_export_menu_button.dart';
import 'mnemonic_account_tile.dart';

class MnemonicAccountListView extends ConsumerWidget {
  const MnemonicAccountListView({super.key, required this.mnemonicId});

  static const _paneRadius = BorderRadius.all(Radius.circular(16));
  static const _contentPadding = EdgeInsets.symmetric(horizontal: 24);
  final String mnemonicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(accountListViewModelProvider).entries;
    final accounts = entries.whenData((groups) {
      for (final group in groups) {
        final derivation = group.representative.mnemonicDerivation;
        if (derivation != null &&
            base58.encode(derivation.mnemonicId.bytes) == mnemonicId) {
          return group.accounts;
        }
      }
      return null;
    });
    final id = accounts.asData?.value?.first.mnemonicDerivation?.mnemonicId;
    final l10n = AppLocalizations.of(context);
    final wide = Bp.of(context).isAtLeast(Bp.expanded);
    final surface = Theme.of(context).colorScheme.surfaceContainer;
    return Material(
      color: surface,
      borderRadius: wide ? _paneRadius : BorderRadius.zero,
      clipBehavior: Clip.antiAlias,
      child: Scaffold(
        backgroundColor: surface,
        appBar: AppBar(
          backgroundColor: surface,
          title: Text(l10n.mnemonicAccountListTitle),
          actions: [
            IconButton(
              tooltip: l10n.mnemonicAccountListAddAccount,
              icon: const Icon(Icons.add),
              onPressed: id == null
                  ? null
                  : () => const MnemonicAccountDerivationRoute().goRelative(
                      context,
                    ),
            ),
            SecretExportMenuButton(
              key: ValueKey(mnemonicId),
              label: l10n.mnemonicAccountListExportMnemonic,
              dialogTitle: l10n.mnemonicExportTitle,
              export: id == null
                  ? null
                  : () async {
                      final mnemonic = await ref
                          .read(mnemonicExporterProvider)
                          .export(id);
                      return mnemonic.words.join(' ');
                    },
            ),
          ],
        ),
        body: SafeArea(
          child: switch (accounts) {
            AsyncData(:final value?) => ListView.builder(
              padding: wide ? EdgeInsets.zero : _contentPadding,
              controller: wide
                  ? context
                        .findAncestorStateOfType<NestedScrollViewState>()
                        ?.innerController
                  : null,
              itemCount: value.length,
              itemBuilder: (context, index) =>
                  MnemonicAccountTile(account: value[index]),
            ),
            AsyncData() => Center(
              child: Text(l10n.mnemonicAccountListNotFound),
            ),
            AsyncError() => Center(child: Text(l10n.accountsLoadFailure)),
            AsyncLoading() => const Center(child: CircularProgressIndicator()),
          },
        ),
      ),
    );
  }
}
