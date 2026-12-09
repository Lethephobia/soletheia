import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../account/account_list_tile.dart';
import '../l10n.dart';
import 'transaction_index_label.dart';

class TransactionAccountTile extends StatelessWidget {
  const TransactionAccountTile({
    super.key,
    required this.account,
    required this.index,
    required this.isFirst,
    required this.isLast,
  });

  final TransactionAccount account;
  final int index;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final roles = [
      if (index == 0) l10n.transactionDetailFeePayer,
      if (account.signer) l10n.transactionDetailSigner,
      account.writable
          ? l10n.transactionDetailWritable
          : l10n.transactionDetailReadOnly,
      if (account.source == TransactionAccountSource.lookupTable)
        l10n.transactionDetailLookupTable,
    ];
    return AccountListTile(
      address: account.pubkey,
      isFirst: isFirst,
      isLast: isLast,
      supportingText: roles.join(' · '),
      trailing: TransactionIndexLabel(index.toString()),
    );
  }
}
