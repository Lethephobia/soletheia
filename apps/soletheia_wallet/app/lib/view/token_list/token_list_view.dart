import 'package:material_ui/material_ui.dart';

import '../../account/account_menu_button.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';
import 'token_list.dart';

class TokenListView extends StatelessWidget {
  const TokenListView({super.key, this.selectedMint});

  final String? selectedMint;

  @override
  Widget build(BuildContext context) {
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final body = TokenBalancesBuilder(
      builder: (cluster, lamports, tokens, displayInfos) {
        return TokenList(
          cluster: cluster,
          lamports: lamports,
          tokens: tokens,
          displayInfos: displayInfos,
          selected: wide
              ? tokenDisplayedHolding(tokens, selectedMint)?.mintAccount.address
              : null,
        );
      },
    );
    if (wide) return body;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(AppLocalizations.of(context).tokenTitle),
        actions: const [AccountMenuButton()],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: body,
        ),
      ),
    );
  }
}
