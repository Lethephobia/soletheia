import 'package:application/mnemonic.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../mnemonic.dart';
import '../../responsive.dart';
import '../../routing/root.dart';
import '../../secret_export.dart';
import '../account_list/account_list_tile.dart';
import '../account_list/account_list_view_model.dart';
import 'mnemonic_export_dialog.dart';

class MnemonicAccountListView extends ConsumerWidget {
  const MnemonicAccountListView({super.key, required this.mnemonicId});

  static const _corner = Radius.circular(16);
  static const _innerCorner = Radius.circular(4);
  static const _listInset = 16.0;
  static const _mediumListInset = 24.0;
  static const _fabClearance = 88.0;
  static const _bottomPadding = 16.0;
  static const _rowGap = 4.0;
  static const _appBarActionSpacing = 8.0;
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
    final breakpoint = PaneBreakpoint.of(context);
    final wide = breakpoint.isAtLeast(Bp.expanded);
    final colors = Theme.of(context).colorScheme;
    final listInset = breakpoint == Bp.medium ? _mediumListInset : _listInset;
    final body = switch (accounts) {
      AsyncData(:final value?) => ListView.separated(
        key: ValueKey(wide),
        padding: EdgeInsets.fromLTRB(
          listInset,
          _rowGap,
          listInset,
          wide ? _bottomPadding : _fabClearance,
        ),
        primary: wide ? false : null,
        itemCount: value.length,
        separatorBuilder: (context, index) => const SizedBox(height: _rowGap),
        itemBuilder: (context, index) {
          return AccountListTile(
            key: ValueKey(value[index].address),
            color: colors.surfaceContainerHigh,
            supportingText:
                value[index].mnemonicDerivation!.derivationPath.value,
            account: value[index],
            borderRadius: BorderRadius.vertical(
              top: index == 0 ? _corner : _innerCorner,
              bottom: index == value.length - 1 ? _corner : _innerCorner,
            ),
          );
        },
      ),
      AsyncData() => Center(child: Text(l10n.mnemonicAccountListNotFound)),
      AsyncError() => Center(child: Text(l10n.accountsLoadFailure)),
      AsyncLoading() => const Center(child: CircularProgressIndicator()),
    };
    void deriveAccount() {
      const MnemonicAccountDerivationRoute().goRelative(context);
    }

    final appBar = AppBar(
      backgroundColor: colors.surfaceContainer,
      scrolledUnderElevation: 0,
      title: Text(l10n.mnemonicAccountListTitle),
      actions: [
        if (wide) ...[
          IconButton(
            tooltip: l10n.mnemonicAccountListDeriveAccount,
            icon: const Icon(Icons.add),
            onPressed: id == null ? null : deriveAccount,
          ),
          const SizedBox(width: _appBarActionSpacing),
        ],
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
    final scaffold = Scaffold(
      backgroundColor: Colors.transparent,
      appBar: appBar,
      floatingActionButton: switch (breakpoint) {
        Bp.medium when id != null => FloatingActionButton.extended(
          heroTag: null,
          tooltip: l10n.mnemonicAccountListDeriveAccount,
          onPressed: deriveAccount,
          icon: const Icon(Icons.add),
          label: Text(l10n.mnemonicAccountListDeriveAccount),
        ),
        Bp.compact when id != null => FloatingActionButton(
          heroTag: null,
          tooltip: l10n.mnemonicAccountListDeriveAccount,
          onPressed: deriveAccount,
          child: const Icon(Icons.add),
        ),
        _ => null,
      },
      body: body,
    );
    return Material(
      color: colors.surfaceContainer,
      borderRadius: wide ? const BorderRadius.all(_corner) : BorderRadius.zero,
      clipBehavior: wide ? Clip.antiAlias : Clip.none,
      child: SafeArea(child: scaffold),
    );
  }
}
