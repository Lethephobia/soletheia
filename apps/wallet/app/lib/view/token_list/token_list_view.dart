import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../shell/account_tokens.dart';
import '../../wallet_account/wallet_account_menu_button.dart';
import 'token_list.dart';

class TokenListView extends StatelessWidget {
  const TokenListView({super.key, this.selectedMint, this.selectedAssetId});

  final String? selectedMint;
  final String? selectedAssetId;

  @override
  Widget build(BuildContext context) {
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final tabs = DefaultTabController.of(context);
    final body = ListenableBuilder(
      listenable: tabs,
      builder: (context, _) {
        return TokenList(
          nonFungible: tabs.index == 1,
          selectedMint: selectedMint,
          selectedAssetId: selectedAssetId,
        );
      },
    );
    if (wide) return body;
    final scoped = AccountTokensShell.addressOf(context) != null;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: scoped
            ? BackButton(
                onPressed: () =>
                    Navigator.of(context, rootNavigator: true).pop(),
              )
            : null,
        title: Text(scoped ? l10n.accountTokensTitle : l10n.tokenTitle),
        actions: scoped ? const [] : const [WalletAccountMenuButton()],
      ),
      body: SafeArea(child: body),
    );
  }
}
