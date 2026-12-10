import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../account/account_list_tile.dart';
import '../l10n.dart';
import 'transaction_history_labels.dart';
import 'transaction_index_label.dart';

class TransactionAccountTile extends StatelessWidget {
  const TransactionAccountTile({
    super.key,
    required this.account,
    required this.index,
    this.body,
    this.isFirst = true,
    this.isLast = true,
  });

  final TransactionAccount account;
  final TransactionAccountIndex index;
  final Widget? body;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AccountListTile(
      address: account.pubkey,
      isFirst: isFirst,
      isLast: isLast,
      titleSuffix: TransactionHistoryLabels.accountRoles(l10n, account, index),
      trailing: TransactionIndexLabel(index.value.toString()),
      body: body,
    );
  }
}
