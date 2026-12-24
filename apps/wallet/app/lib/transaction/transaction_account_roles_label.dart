import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';

class TransactionAccountRolesLabel extends StatelessWidget {
  const TransactionAccountRolesLabel({
    super.key,
    required this.index,
    required this.account,
  });

  final TransactionAccountIndex index;
  final TransactionAccount account;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    const separator = TextSpan(text: ' · ');
    return Text.rich(
      TextSpan(
        text: '#${index.value}',
        children: [
          if (index.value == 0) ...[
            separator,
            TextSpan(
              text: l10n.transactionDetailFeePayer,
              style: TextStyle(color: colors.primary),
            ),
          ],
          if (account.signer) ...[
            separator,
            TextSpan(
              text: l10n.transactionDetailSigner,
              style: TextStyle(color: colors.primary),
            ),
          ],
          separator,
          if (account.writable)
            TextSpan(
              text: l10n.transactionDetailWritable,
              style: TextStyle(color: colors.tertiary),
            )
          else
            TextSpan(text: l10n.transactionDetailReadOnly),
          if (account.source == TransactionAccountSource.lookupTable) ...[
            separator,
            TextSpan(text: l10n.transactionDetailLookupTable),
          ],
        ],
      ),
    );
  }
}
