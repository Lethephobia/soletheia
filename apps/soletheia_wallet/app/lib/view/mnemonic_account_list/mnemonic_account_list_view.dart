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

  static const _corner = Radius.circular(16);
  static const _rowGap = 4.0;
  static const _appBarActionSpacing = 8.0;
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
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: Padding(
          padding: wide ? EdgeInsets.zero : _contentPadding,
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: surface,
              scrolledUnderElevation: 0,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: _corner),
              ),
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
                const SizedBox(width: _appBarActionSpacing),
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
            body: switch (accounts) {
              AsyncData(:final value?) => ListView.separated(
                key: ValueKey(wide),
                padding: const EdgeInsets.only(top: _rowGap),
                controller: wide
                    ? context
                          .findAncestorStateOfType<NestedScrollViewState>()
                          ?.innerController
                    : null,
                itemCount: value.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: _rowGap),
                itemBuilder: (context, index) {
                  return MnemonicAccountTile(
                    account: value[index],
                    borderRadius: index == 0
                        ? const BorderRadius.vertical(bottom: _corner)
                        : const BorderRadius.all(_corner),
                  );
                },
              ),
              AsyncData() => Center(
                child: Text(l10n.mnemonicAccountListNotFound),
              ),
              AsyncError() => Center(child: Text(l10n.accountsLoadFailure)),
              AsyncLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
            },
          ),
        ),
      ),
    );
  }
}
