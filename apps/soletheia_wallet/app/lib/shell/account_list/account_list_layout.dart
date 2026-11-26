import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../view/account_list/account_list_mnemonic_menu.dart';

class AccountListLayout extends StatelessWidget {
  const AccountListLayout({
    super.key,
    required this.list,
    required this.navigator,
  });

  static const _bodyPadding = EdgeInsets.fromLTRB(24, 4, 24, 16);
  static const _paneSpacing = 24.0;

  final Widget list;
  final Widget navigator;

  @override
  Widget build(BuildContext context) {
    if (!PaneBreakpoint.of(context).isAtLeast(Bp.expanded)) return navigator;
    return Scaffold(
      appBar: AppBar(
        notificationPredicate: (_) => false,
        leading: BackButton(onPressed: () => Navigator.of(context).pop()),
        title: Text(AppLocalizations.of(context).accountListTitle),
        actions: const [AccountListMnemonicMenu()],
      ),
      body: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: Padding(
          padding: _bodyPadding,
          child: Row(
            children: [
              ListPane(child: list),
              const SizedBox(width: _paneSpacing),
              Expanded(child: navigator),
            ],
          ),
        ),
      ),
    );
  }
}
