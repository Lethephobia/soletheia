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

  static const _avatarRadius = 18.0;
  static const _maxBalanceWidthFraction = 1 / 3;

  @override
  Widget build(BuildContext context) {
    final address = account.address.value.toBase58();
    final amount = account.amount.toDecimalString(decimals);
    final l10n = AppLocalizations.of(context);
    final balance = symbol.isEmpty
        ? amount
        : l10n.tokenAmountWithSymbol(amount, symbol);
    return LayoutBuilder(
      builder: (context, constraints) {
        return TokenDetailTile(
          onTap: () => AccountDetailRoute.open(context, account.address.value),
          leading: const CircleAvatar(
            radius: _avatarRadius,
            child: Icon(Icons.account_balance_wallet_outlined),
          ),
          title: Text(
            account.isAssociated
                ? l10n.tokenAccountTileAssociatedTitle
                : l10n.tokenAccountTileTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Tooltip(
              message: address,
              excludeFromSemantics: true,
              child: Text(
                address,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          trailing: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: constraints.maxWidth * _maxBalanceWidthFraction,
            ),
            child: Tooltip(
              message: balance,
              excludeFromSemantics: true,
              child: Text(
                balance,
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
