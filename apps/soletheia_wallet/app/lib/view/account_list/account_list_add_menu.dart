import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../fab_menu.dart';
import '../../l10n.dart';
import '../../routing/root.dart';
import 'account_list_view_model.dart';

class AccountListAddMenu extends ConsumerWidget {
  const AccountListAddMenu({super.key, this.mnemonicId});

  final String? mnemonicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canDerive =
        mnemonicId != null &&
        ref.watch(
          accountListViewModelProvider.select((state) {
            return state.entries.asData?.value.any(
                  (entry) => entry.encodedMnemonicId == mnemonicId,
                ) ??
                false;
          }),
        );
    return FabMenu(
      key: ValueKey(mnemonicId),
      tooltip: l10n.accountListAddAccount,
      actions: [
        (
          label: l10n.accountListCreateAccount,
          icon: Icons.add,
          onPressed: () =>
              const MnemonicAccountCreationRoute().goRelative(context),
        ),
        (
          label: l10n.accountListImportMnemonic,
          icon: Icons.text_snippet_outlined,
          onPressed: () =>
              const MnemonicAccountImportRoute().goRelative(context),
        ),
        (
          label: l10n.accountListImportPrivateKey,
          icon: Icons.key_outlined,
          onPressed: () =>
              const PrivateKeyAccountImportRoute().goRelative(context),
        ),
        if (canDerive)
          (
            label: l10n.mnemonicAccountListDeriveAccount,
            icon: Icons.account_tree_outlined,
            onPressed: () =>
                const MnemonicAccountDerivationRoute().goRelative(context),
          ),
      ],
    );
  }
}
