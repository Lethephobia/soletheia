import 'package:material_ui/material_ui.dart';

import '../../account/account_menu_button.dart';
import '../../l10n.dart';
import '../../responsive.dart';

class TokenListLayout extends StatelessWidget {
  const TokenListLayout({
    super.key,
    required this.navigator,
    required this.list,
  });

  final Widget navigator;
  final Widget list;
  static const _padding = 16.0;

  @override
  Widget build(BuildContext context) {
    if (!PaneBreakpoint.of(context).isAtLeast(Bp.expanded)) return navigator;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        notificationPredicate: (_) => false,
        automaticallyImplyLeading: false,
        title: Text(l10n.tokenTitle),
        actions: const [AccountMenuButton()],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_padding, 0, _padding, _padding),
          child: Row(
            children: [
              ListPane(child: list),
              const SizedBox(width: _padding),
              Expanded(child: navigator),
            ],
          ),
        ),
      ),
    );
  }
}
