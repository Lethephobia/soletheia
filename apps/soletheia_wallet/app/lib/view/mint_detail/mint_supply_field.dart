import 'package:application/token.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';

class MintSupplyField extends StatelessWidget {
  const MintSupplyField({
    super.key,
    required this.supply,
    required this.decimals,
    required this.symbol,
  });

  final TokenAmount supply;
  final TokenDecimals decimals;
  final TokenSymbol? symbol;

  static final _groupBoundary = RegExp(r'(?<=\d)(?=(?:\d{3})+$)');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final separators = NumberFormat.decimalPattern(l10n.localeName).symbols;
    // Group the exact integer digits without converting the supply to a double.
    final parts = supply.toDecimalString(decimals).split('.');
    parts.first = parts.first.replaceAll(_groupBoundary, separators.GROUP_SEP);
    final amount = parts.join(separators.DECIMAL_SEP);
    return TokenDetailField(
      label: l10n.mintDetailSupply,
      value: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TokenAmountLabel(
            amount: amount,
            symbol: symbol,
            symbolStyle: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
          Text(
            l10n.mintDetailSupplyDecimals(decimals.value),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
