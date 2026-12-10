import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token/format_decimal_amount.dart';
import '../../token/token_amount_label.dart';

class TransactionBalanceChangeBody extends StatelessWidget {
  const TransactionBalanceChangeBody._({
    required this.delta,
    required this.before,
    required this.after,
    this.symbol,
    this.mint,
    this.lamports,
  });

  factory TransactionBalanceChangeBody.sol({
    required Lamports before,
    required Lamports after,
  }) {
    final amount = after.value - before.value;
    final sign = amount.isNegative ? '-' : '+';
    return TransactionBalanceChangeBody._(
      delta: '$sign${Lamports(amount.abs()).toSol().toDecimalString()}',
      before: before.toSol().toDecimalString(),
      after: after.toSol().toDecimalString(),
      lamports: '$sign${amount.abs()}',
    );
  }

  factory TransactionBalanceChangeBody.token({
    required TransactionTokenBalanceChange change,
    required TokenSymbol? symbol,
  }) {
    return TransactionBalanceChangeBody._(
      delta:
          '${change.amount.isNegative ? '' : '+'}${change.toDecimalString()}',
      before: change.before.toDecimalString(change.decimals),
      after: change.after.toDecimalString(change.decimals),
      symbol: symbol,
      mint: change.mint,
    );
  }

  final String delta;
  final String before;
  final String after;
  final TokenSymbol? symbol;
  final MintAccountAddress? mint;
  final String? lamports;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final unit = mint == null ? TokenSymbol(l10n.tokenSolUnit) : symbol;
    final supportingStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    String format(String value) => formatDecimalAmount(value, l10n.localeName);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TokenAmountLabel(
          amount: format(delta),
          symbol: unit,
          symbolStyle: supportingStyle,
        ),
        DefaultTextStyle.merge(
          style: supportingStyle,
          child: TokenAmountLabel(
            amount: l10n.transactionDetailTokenBalanceRange(
              format(before),
              format(after),
            ),
            symbol: unit,
            symbolStyle: supportingStyle,
          ),
        ),
        if (lamports case final amount?)
          Text(l10n.tokenLamports(format(amount)), style: supportingStyle),
        if (mint case final address? when unit?.value.trim().isNotEmpty != true)
          Text(address.value.toBase58(), style: supportingStyle),
      ],
    );
  }
}
