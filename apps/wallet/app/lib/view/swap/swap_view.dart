import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../wallet_account/wallet_account_menu_button.dart';

class SwapView extends StatelessWidget {
  const SwapView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: const [WalletAccountMenuButton()],
        title: Text(AppLocalizations.of(context).tradeTitle),
      ),
    );
  }
}
