import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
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
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(AppLocalizations.of(context).tokenTitle),
        actions: const [WalletAccountMenuButton()],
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
