import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token/token_amount_label.dart';
import 'transaction_account_item.dart';

class TransactionBalanceChanges extends StatelessWidget {
  const TransactionBalanceChanges({super.key, required this.item});

  final TransactionAccountItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sol = item.solChange;
    final delta = sol == null ? null : sol.after.value - sol.before.value;

    Widget amount(String value, TokenSymbol? symbol) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerEnd,
        child: TokenAmountLabel(
          amount: value,
          symbol: symbol,
          symbolStyle: null,
          maxLines: 1,
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return ConstrainedBox(
          constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.45),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (item.tokenChange case final change?)
                amount(
                  '${change.amount.isNegative ? '' : '+'}${change.toDecimalString()}',
                  item.symbol,
                ),
              if (delta != null)
                amount(
                  '${delta.isNegative ? '-' : '+'}${Lamports(delta.abs()).toSol().toDecimalString()}',
                  TokenSymbol(l10n.tokenSolUnit),
                ),
            ],
          ),
        );
      },
    );
  }
}
