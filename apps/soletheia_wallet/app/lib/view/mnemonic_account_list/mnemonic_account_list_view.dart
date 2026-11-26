import 'package:application/mnemonic.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../mnemonic.dart';
import '../../routing/root.dart';
import '../../secret_export.dart';
import '../account_list/account_group_pane.dart';
import '../account_list/account_list_view_model.dart';
import 'mnemonic_export_dialog.dart';

class MnemonicAccountListView extends ConsumerWidget {
  const MnemonicAccountListView({super.key, required this.mnemonicId});

  static const _appBarActionSpacing = 8.0;
  final String mnemonicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(accountListViewModelProvider).entries;
    final group = entries.whenData((groups) {
      for (final group in groups) {
        final id = group.mnemonicId;
        if (id != null && base58.encode(id.bytes) == mnemonicId) return group;
      }
      return null;
    });
    final id = group.asData?.value?.mnemonicId;
    final l10n = AppLocalizations.of(context);
    void deriveAccount() {
      const MnemonicAccountDerivationRoute().goRelative(context);
    }

    return AccountGroupPane(
      title: l10n.mnemonicAccountListTitle,
      emptyLabel: l10n.mnemonicAccountListNotFound,
      accounts: group.whenData((entry) => entry?.accounts),
      actions: [
        IconButton(
          tooltip: l10n.mnemonicAccountListDeriveAccount,
          icon: const Icon(Icons.add),
          onPressed: id == null ? null : deriveAccount,
        ),
        const SizedBox(width: _appBarActionSpacing),
        SecretExportMenuButton<Mnemonic>(
          key: ValueKey(mnemonicId),
          label: l10n.mnemonicAccountListExportMnemonic,
          dialogBuilder: (context, mnemonic) =>
              MnemonicExportDialog(mnemonic: mnemonic),
          export: id == null
              ? null
              : () => ref.read(mnemonicExporterProvider).export(id),
        ),
      ],
    );
  }
}
