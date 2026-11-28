import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/token_list.dart';
import '../../token.dart';

class TokenAccountTile extends StatelessWidget {
  const TokenAccountTile({
    super.key,
    required this.account,
    required this.decimals,
    required this.symbol,
  });

  final TokenAccount account;
  final TokenDecimals decimals;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    final address = account.address.value.toBase58();
    final amount = account.amount.toDecimalString(decimals);
    final l10n = AppLocalizations.of(context);
    final balance = symbol.isEmpty
        ? amount
        : l10n.tokenAmountWithSymbol(amount, symbol);
    return TokenDetailTile(
      onTap: () {
        TokenAccountDetailRoute(
          mint: account.mint.value.toBase58(),
          tokenAccountAddress: address,
        ).go(context);
      },
      title: Tooltip(
        triggerMode: TooltipTriggerMode.manual,
        message: address,
        child: Text(address, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      subtitle: Text(
        account.isAssociated
            ? l10n.tokenAccountAmountWithAta(balance)
            : balance,
      ),
    );
  }
}
