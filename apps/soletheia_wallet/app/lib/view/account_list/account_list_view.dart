import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'account_list_add_menu.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../routing/account_list.dart';
import 'account_list_tile.dart';
import 'account_list_view_model.dart';

class AccountListView extends ConsumerWidget {
  static const _fabClearance = EdgeInsets.only(bottom: 88);
  static const _tileSpacing = 2.0;

  const AccountListView({
    super.key,
    this.selectedAddress,
    this.selectedMnemonicId,
  });

  final String? selectedAddress;
  final String? selectedMnemonicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(accountListViewModelProvider);
    final l10n = AppLocalizations.of(context);
    final isTwoPane = Bp.of(context).isAtLeast(Bp.expanded);
    return Scaffold(
      appBar: isTwoPane
          ? null
          : AppBar(
              leading: BackButton(onPressed: () => context.pop()),
              title: Text(l10n.accountListTitle),
            ),
      floatingActionButton: isTwoPane
          ? null
          : const AccountListAddMenu.floating(),
      body: SafeArea(
        child: AccountPaneBody(
          child: switch (state.entries) {
            AsyncData(:final value) => ListView.separated(
              padding: isTwoPane ? null : _fabClearance,
              primary: isTwoPane ? false : null,
              separatorBuilder: (_, _) => const SizedBox(height: _tileSpacing),
              itemCount: value.length,
              itemBuilder: (context, index) {
                final entry = value[index];
                final account = entry.representative;
                final address = base58.encode(account.address.bytes);
                final derivation = account.mnemonicDerivation;
                final mnemonicId = derivation == null
                    ? null
                    : base58.encode(derivation.mnemonicId.bytes);
                return HeroMode(
                  enabled: mnemonicId == null,
                  child: AccountListTile(
                    address: account.address,
                    addressText: address,
                    supportingText: account.mnemonicDerivation == null
                        ? l10n.accountListImportedPrivateKey
                        : l10n.accountListMnemonicCount(entry.accounts.length),
                    isFirst: index == 0,
                    isLast: index == value.length - 1,
                    isSelected:
                        (mnemonicId != null &&
                            mnemonicId == selectedMnemonicId) ||
                        selectedMnemonicId == null &&
                            selectedAddress != null &&
                            entry.accounts.any(
                              (member) =>
                                  base58.encode(member.address.bytes) ==
                                  selectedAddress,
                            ),
                    onTap: () {
                      final route = mnemonicId == null
                          ? AccountDetailRoute(address: address)
                          : MnemonicAccountListRoute(mnemonicId: mnemonicId);
                      final segments = GoRouterState.of(context)
                          .uri
                          .pathSegments;
                      final listIndex = segments.lastIndexOf(
                        const AccountListRoute().subLocation,
                      );
                      final listUri = Uri(
                        pathSegments: ['', ...segments.take(listIndex + 1), ''],
                      );
                      context.go(
                        listUri.resolve(route.relativeLocation).toString(),
                      );
                    },
                  ),
                );
              },
            ),
            AsyncError() => Center(child: Text(l10n.accountsLoadFailure)),
            AsyncLoading() => const Center(child: CircularProgressIndicator()),
          },
        ),
      ),
    );
  }
}
