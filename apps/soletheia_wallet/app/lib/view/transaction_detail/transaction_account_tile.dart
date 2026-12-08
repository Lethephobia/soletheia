import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/token_list.dart';
import '../../token/token_detail_tile.dart';

class TransactionAccountTile extends StatelessWidget {
  const TransactionAccountTile({
    super.key,
    required this.account,
    required this.index,
    required this.isLast,
  });

  static const _avatarRadius = 18.0;
  static const _numberPadding = EdgeInsets.all(4);

  final TransactionAccount account;
  final int index;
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
    return TokenDetailTile(
      isFirst: index == 0,
      isLast: isLast,
      leading: CircleAvatar(
        radius: _avatarRadius,
        child: Padding(
          padding: _numberPadding,
          child: FittedBox(fit: BoxFit.scaleDown, child: Text('#$index')),
        ),
      ),
      title: Text(roles.join(' · ')),
      subtitle: Text(
        account.pubkey.toBase58(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () => AccountDetailRoute.open(context, account.pubkey),
    );
  }
}
