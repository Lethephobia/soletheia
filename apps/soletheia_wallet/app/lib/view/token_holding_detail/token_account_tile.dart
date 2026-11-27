import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/token_list.dart';

class TokenAccountTile extends StatelessWidget {
  const TokenAccountTile({
    super.key,
    required this.account,
    required this.decimals,
    required this.symbol,
  });

  static const _radius = BorderRadius.all(Radius.circular(16));

  final TokenAccount account;
  final TokenDecimals decimals;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    final address = base58.encode(account.address.value.bytes);
    final amount = account.amount.toDecimalString(decimals);
    final l10n = AppLocalizations.of(context);
    final balance = symbol.isEmpty
        ? amount
        : l10n.tokenAmountWithSymbol(amount, symbol);
    return Card(
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(borderRadius: _radius),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: () {
          TokenAccountDetailRoute(
            mint: base58.encode(account.mint.value.bytes),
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
      ),
    );
  }
}
