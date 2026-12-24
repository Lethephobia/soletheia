import 'package:application/wallet_account.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../button_group.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import 'wallet_account_list_tile.dart';

class WalletAccountGroupPane extends StatelessWidget {
  const WalletAccountGroupPane({
    super.key,
    required this.title,
    required this.actions,
    required this.walletAccounts,
    this.emptyLabel,
  });

  final String title;
  final List<ButtonGroupAction> actions;
  final AsyncValue<List<WalletAccount>?> walletAccounts;
  final String? emptyLabel;
  static const _corner = Radius.circular(16);
  static const _listInset = 16.0;
  static const _mediumListInset = 24.0;
  static const _actionGap = 16.0;
  static const _rowGap = 4.0;

  @override
  Widget build(BuildContext context) {
    final breakpoint = PaneBreakpoint.of(context);
    final wide = breakpoint.isAtLeast(Bp.expanded);
    final colors = Theme.of(context).colorScheme;
    final listInset = breakpoint == Bp.medium ? _mediumListInset : _listInset;
    final body = switch (walletAccounts) {
      AsyncData(:final value?) when value.isNotEmpty => ListView.separated(
        key: ValueKey(wide),
        padding: EdgeInsets.symmetric(
          horizontal: listInset,
          vertical: _actionGap,
        ),
        primary: wide ? false : null,
        itemCount: value.length + 1,
        separatorBuilder: (context, index) =>
            SizedBox(height: index == 0 ? _actionGap : _rowGap),
        itemBuilder: (context, position) {
          if (position == 0) {
            return DetailPaneContent(
              child: StandardButtonGroup(actions: actions),
            );
          }
          final index = position - 1;
          return DetailPaneContent(
            key: ValueKey(value[index].address),
            child: WalletAccountListTile(
              supportingText:
                  value[index].mnemonicDerivation?.derivationPath.value,
              walletAccount: value[index],
              borderRadius: BorderRadius.vertical(
                top: index == 0 ? _corner : Radius.zero,
                bottom: index == value.length - 1 ? _corner : Radius.zero,
              ),
            ),
          );
        },
      ),
      AsyncData() =>
        emptyLabel == null
            ? const SizedBox.shrink()
            : Center(child: Text(emptyLabel!)),
      AsyncError() || AsyncLoading() => Center(
        child: CircularProgressIndicator(
          semanticsLabel: AppLocalizations.of(context).walletAccountsLoading,
        ),
      ),
    };
    final appBar = AppBar(
      backgroundColor: colors.surface,
      scrolledUnderElevation: 0,
      title: Text(title),
    );
    final scaffold = Scaffold(
      backgroundColor: Colors.transparent,
      appBar: appBar,
      body: body,
    );
    return Material(
      color: colors.surface,
      borderRadius: wide ? const BorderRadius.all(_corner) : BorderRadius.zero,
      clipBehavior: wide ? Clip.antiAlias : Clip.none,
      child: SafeArea(child: scaffold),
    );
  }
}
