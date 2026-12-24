import 'package:material_ui/material_ui.dart';

import '../button_group.dart';
import '../l10n.dart';
import '../routing/account_transactions.dart';

class AccountTransactionsButton extends StatelessWidget {
  const AccountTransactionsButton({super.key});

  static ButtonGroupAction action(BuildContext context) => (
    label: AppLocalizations.of(context).accountTransactionsAction,
    icon: Icons.history,
    onPressed: () => AccountTransactionsRoute.open(context),
  );

  @override
  Widget build(BuildContext context) {
    return StandardButtonGroup(actions: [action(context)]);
  }
}
