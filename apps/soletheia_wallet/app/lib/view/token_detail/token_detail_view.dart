import 'package:material_ui/material_ui.dart';

import '../../account/account_menu_button.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';
import 'token_detail.dart';

class TokenDetailView extends StatelessWidget {
  const TokenDetailView({super.key, this.mint});

  final String? mint;

  @override
  Widget build(BuildContext context) {
    final wide = Bp.of(context).isAtLeast(Bp.expanded);
    final body = TokenBalancesBuilder(
      showStatus: !wide,
      builder: (_, _, tokens, displayInfos) {
        final token = tokenDisplayedHolding(tokens, mint);
        if (token != null) {
          return TokenDetail(
            token,
            info: displayInfos[token.mintAccount.address]!,
          );
        }
        if (mint == null) return const SizedBox.shrink();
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
        title: Text(AppLocalizations.of(context).tokenDetailsTitle),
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
