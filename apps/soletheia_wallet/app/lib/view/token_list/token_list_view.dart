import 'package:material_ui/material_ui.dart';

import '../../account/account_menu_button.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';
import 'token_list.dart';

class TokenListView extends StatelessWidget {
  const TokenListView({super.key, this.selectedMint, this.selectedSample});

  final String? selectedMint;
  final SampleNft? selectedSample;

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
          selectedSample: selectedSample,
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
