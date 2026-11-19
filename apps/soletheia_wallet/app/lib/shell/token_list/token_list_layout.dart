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
    if (!Bp.of(context).isAtLeast(Bp.expanded)) return navigator;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.tokenTitle),
        actions: const [AccountMenuButton()],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_padding, 0, _padding, _padding),
          child: Row(
            children: [
              Expanded(flex: 46, child: list),
              const SizedBox(width: _padding),
              Expanded(flex: 54, child: navigator),
            ],
          ),
        ),
      ),
    );
  }
}
