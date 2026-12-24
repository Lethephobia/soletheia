import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../token/sol_avatar.dart';
import '../token/token_amount_label.dart';
import '../token/token_avatar.dart';
import 'transaction_account_item.dart';

class TransactionBalanceChanges extends StatelessWidget {
  const TransactionBalanceChanges({super.key, required this.item});

  final TransactionAccountItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sol = item.solChange;
    final delta = sol == null ? null : sol.after.value - sol.before.value;

    Widget amount(Widget avatar, String value, TokenSymbol? symbol) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          ExcludeSemantics(
            child: SizedBox.square(
              dimension: 16,
              child: FittedBox(child: avatar),
            ),
          ),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: TokenAmountLabel(
                amount: value,
                symbol: symbol,
                symbolStyle: null,
                maxLines: 1,
              ),
            ),
          ),
        ],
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
                  TokenAvatar(item.tokenInfo),
                  '${change.amount.isNegative ? '' : '+'}${change.toDecimalString()}',
                  item.tokenInfo.symbol,
                ),
              if (delta != null)
                amount(
                  const SolAvatar(),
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
