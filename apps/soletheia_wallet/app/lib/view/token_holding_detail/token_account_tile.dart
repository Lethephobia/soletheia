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
    required this.image,
  });

  final TokenAccount account;
  final TokenDecimals decimals;
  final String symbol;
  final TokenImageUri? image;

  static const _maxAmountWidthFraction = 1 / 3;

  @override
  Widget build(BuildContext context) {
    final address = account.address.value.toBase58();
    final l10n = AppLocalizations.of(context);
    final amount = formatDecimal(
      account.amount.toDecimalString(decimals),
      l10n.localeName,
    );
    final amountLabel = symbol.isEmpty
        ? amount
        : l10n.tokenAmountWithSymbol(amount, symbol);
    return LayoutBuilder(
      builder: (context, constraints) {
        return TokenDetailTile(
          onTap: () => AccountDetailRoute.open(context, account.address.value),
          leading: TokenAccountAvatar(image: image),
          title: Text(
            account.isAssociated
                ? l10n.tokenAccountTileAssociatedTitle
                : l10n.tokenAccountTileTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(address, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: constraints.maxWidth * _maxAmountWidthFraction,
            ),
            child: Tooltip(
              message: amountLabel,
              excludeFromSemantics: true,
              child: Text(
                amountLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
              ),
            ),
          ),
        );
      },
    );
  }
}
