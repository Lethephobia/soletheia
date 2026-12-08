import 'package:application/token.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return TokenDetailField(
      label: l10n.mintDetailSupply,
      value: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TokenAmountLabel(
            amount: formatDecimalAmount(
              supply.toDecimalString(decimals),
              l10n.localeName,
            ),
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
