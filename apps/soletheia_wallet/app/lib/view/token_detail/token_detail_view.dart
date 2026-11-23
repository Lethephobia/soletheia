import 'package:material_ui/material_ui.dart';

import '../../account/account_menu_button.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';
import 'token_detail.dart';

class TokenDetailView extends StatelessWidget {
  const TokenDetailView({super.key, required this.mint});

  final String mint;

  @override
  Widget build(BuildContext context) {
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final body = TokenBalancesBuilder(
      showStatus: !wide,
      builder: (_, _, tokens, displayInfos) {
        final token = tokenDisplayedHolding(tokens, mint);
        if (token != null) {
          return TokenDetail(
            token,
            info: displayInfos[token.mintAccount.address]!,
            showNameTitle: wide,
          );
        }
        final l10n = AppLocalizations.of(context);
        return Center(
          child: Text(
            tokens.isEmpty ? l10n.tokenSplEmpty : l10n.tokenMissingHolding,
          ),
        );
      },
    );
    if (wide) return body;
    return Scaffold(
      appBar: AppBar(
        title: TokenBalancesBuilder(
          showStatus: false,
          builder: (_, _, tokens, displayInfos) {
            final l10n = AppLocalizations.of(context);
            final token = tokenDisplayedHolding(tokens, mint);
            if (token == null) return Text(l10n.tokenDetailsTitle);
            return SelectionArea(
              child: Text(
                tokenDisplayName(
                  token.mintAccount.address,
                  displayInfos[token.mintAccount.address]!,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            );
          },
        ),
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
