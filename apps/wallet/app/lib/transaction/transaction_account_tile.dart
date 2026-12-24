import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../account/account_list_tile.dart';
import 'transaction_account_roles_label.dart';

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
    final account = transaction.accountAt(index);
    return AccountListTile(
      isClosed:
          isPrevious || (transaction.meta?.isAccountClosedAt(index) ?? false),
      canOpen: !isPrevious,
      address: account.pubkey,
      isFirst: isFirst,
      isLast: isLast,
      titleSuffix: TransactionAccountRolesLabel(index: index, account: account),
      wrapTitleSuffix: index.value == 0,
      trailing: trailing,
    );
  }
}
