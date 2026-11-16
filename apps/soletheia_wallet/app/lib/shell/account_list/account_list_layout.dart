import 'package:material_ui/material_ui.dart';

import '../../view/account_list/account_list_add_menu.dart';
import '../../l10n.dart';
import '../../responsive.dart';

class AccountListLayout extends StatelessWidget {
  const AccountListLayout({
    super.key,
    required this.list,
    required this.navigator,
  });

  static const _bodyPadding = EdgeInsets.fromLTRB(24, 4, 24, 0);
  static const _paneSpacing = 24.0;

  static const _expandedListWidth = 360.0;
  static const _largeListWidth = 412.0;

  final Widget list;
  final Widget navigator;

  @override
  Widget build(BuildContext context) {
    final breakpoint = Bp.of(context);
    if (!breakpoint.isAtLeast(Bp.expanded)) return navigator;
    final listWidth = breakpoint.isAtLeast(Bp.large)
        ? _largeListWidth
        : _expandedListWidth;
    return Scaffold(
      appBar: AppBar(
        notificationPredicate: (_) => false,
        leading: BackButton(onPressed: () => Navigator.of(context).pop()),
        title: Text(AppLocalizations.of(context).accountListTitle),
        actions: const [AccountListAddMenu()],
      ),
      body: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: Padding(
          padding: _bodyPadding,
          child: Row(
            children: [
              SizedBox(width: listWidth, child: list),
              const SizedBox(width: _paneSpacing),
              Expanded(child: navigator),
            ],
          ),
        ),
      ),
    );
  }
}
