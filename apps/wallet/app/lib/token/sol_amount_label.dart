import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../responsive.dart';
import 'token_amount_label.dart';

class SolAmountLabel extends StatelessWidget {
  const SolAmountLabel({
    super.key,
    required this.lamports,
    this.amountStyle,
    this.selectable = false,
  });

  final Lamports lamports;
  final bool selectable;
  final TextStyle? amountStyle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final supportingStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final supporting = l10n.tokenLamports(
      formatDecimal(lamports.value.toString(), l10n.localeName),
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
            selectable: selectable,
            amount: lamports.toSol().toDecimalString(),
            symbol: TokenSymbol(l10n.tokenSolUnit),
            symbolStyle: supportingStyle,
          ),
        ),
        if (selectable)
          DetailValueText.numbers(supporting, style: supportingStyle)
        else
          Text(supporting, style: supportingStyle),
      ],
    );
  }
}
