import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../view/wallet_account_list/wallet_account_list_add_menu.dart';

class WalletAccountListLayout extends StatelessWidget {
  const WalletAccountListLayout({
    super.key,
    required this.list,
    required this.navigator,
    this.selectedMnemonicId,
  });

  static const _bodyPadding = EdgeInsets.fromLTRB(24, 4, 24, 16);
  static const _paneSpacing = 24.0;

  final Widget list;
  final Widget navigator;
  final String? selectedMnemonicId;

  @override
  Widget build(BuildContext context) {
    if (!PaneBreakpoint.of(context).isAtLeast(Bp.expanded)) return navigator;
    return Scaffold(
      appBar: AppBar(
        notificationPredicate: (_) => false,
        leading: BackButton(onPressed: () => Navigator.of(context).pop()),
        title: Text(AppLocalizations.of(context).walletAccountListTitle),
      ),
      floatingActionButton: WalletAccountListAddMenu(
        mnemonicId: selectedMnemonicId,
      ),
      body: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: Padding(
          padding: _bodyPadding,
          child: Row(
            children: [
              ListPane(child: list),
              const SizedBox(width: _paneSpacing),
              Expanded(child: DetailPane.measure(child: navigator)),
            ],
          ),
        ),
      ),
    );
  }
}
