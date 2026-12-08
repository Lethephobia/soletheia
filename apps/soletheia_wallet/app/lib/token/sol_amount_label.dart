import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import 'format_decimal_amount.dart';
import 'token_amount_label.dart';

class SolAmountLabel extends StatelessWidget {
  const SolAmountLabel({super.key, required this.lamports, this.amountStyle});

  final Lamports lamports;
  final TextStyle? amountStyle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final supportingStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DefaultTextStyle.merge(
          style: (amountStyle ?? theme.textTheme.bodyLarge)?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
          child: TokenAmountLabel(
            amount: lamports.toSol().toDecimalString(),
            symbol: TokenSymbol(l10n.tokenSolUnit),
            symbolStyle: supportingStyle,
          ),
        ),
        Text(
          l10n.tokenLamports(
            formatDecimalAmount(lamports.value.toString(), l10n.localeName),
          ),
          style: supportingStyle,
        ),
      ],
    );
  }
}
