import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

class TokenAccountTile extends StatelessWidget {
  const TokenAccountTile({
    super.key,
    required this.account,
    required this.decimals,
    required this.symbol,
    required this.isFirst,
    required this.isLast,
  });

  static const _outerCorner = Radius.circular(16);

  final bool isFirst;
  final bool isLast;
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
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.vertical(
        top: isFirst ? _outerCorner : Radius.zero,
        bottom: isLast ? _outerCorner : Radius.zero,
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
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
