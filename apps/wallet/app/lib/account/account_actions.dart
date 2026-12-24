import 'package:material_ui/material_ui.dart';

import '../button_group.dart';
import '../l10n.dart';
import '../routing/account_tokens.dart';
import '../routing/account_transactions.dart';

class AccountActions extends StatelessWidget {
  const AccountActions({super.key});

  static List<ButtonGroupAction> actions(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return [
      (
        label: l10n.accountTransactionsAction,
        icon: Icons.history,
        onPressed: () => AccountTransactionsRoute.open(context),
      ),
      (
        label: l10n.accountTokensAction,
        icon: Icons.token_outlined,
        onPressed: () => AccountTokensRoute.open(context),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return StandardButtonGroup(actions: actions(context));
  }
}
