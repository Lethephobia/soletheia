import 'package:material_ui/material_ui.dart';

import '../button_group.dart';
import '../l10n.dart';
import '../routing/account_tokens.dart';
import '../routing/account_transactions.dart';

class AccountActions extends StatelessWidget {
  const AccountActions({super.key, this.showTokens = false});

  final bool showTokens;

  static ButtonGroupAction transactions(BuildContext context) {
    return (
      label: AppLocalizations.of(context).accountTransactionsAction,
      icon: Icons.history,
      onPressed: () => AccountTransactionsRoute.open(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StandardButtonGroup(
      actions: [
        transactions(context),
        if (showTokens)
          (
            label: AppLocalizations.of(context).accountTokensAction,
            icon: Icons.token_outlined,
            onPressed: () => AccountTokensRoute.open(context),
          ),
      ],
    );
  }
}
