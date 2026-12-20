import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../account/account_list_tile.dart';
import '../l10n.dart';
import 'transaction_history_labels.dart';
import 'transaction_index_label.dart';

class TransactionAccountTile extends StatelessWidget {
  const TransactionAccountTile({
    super.key,
    required this.transaction,
    required this.index,
    this.isPrevious = false,
    this.trailing,
    this.isFirst = true,
    this.isLast = true,
  });

  final Transaction transaction;
  final TransactionAccountIndex index;
  final bool isPrevious;
  final Widget? trailing;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final account = transaction.accountAt(index);
    return AccountListTile(
      isClosed:
          isPrevious || (transaction.meta?.isAccountClosedAt(index) ?? false),
      canOpen: !isPrevious,
      address: account.pubkey,
      isFirst: isFirst,
      isLast: isLast,
      titleSuffix: TransactionIndexLabel(
        index.value.toString(),
        suffix: TransactionHistoryLabels.accountRoles(l10n, account, index),
      ),
      trailing: trailing,
    );
  }
}
