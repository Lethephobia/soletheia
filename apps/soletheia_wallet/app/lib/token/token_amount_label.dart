import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';

class TokenAmountLabel extends StatelessWidget {
  const TokenAmountLabel({
    super.key,
    required this.amount,
    required this.symbol,
    required this.symbolStyle,
    this.maxLines,
  });

  final String amount;
  final TokenSymbol? symbol;
  final TextStyle? symbolStyle;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final formatted = formatDecimal(amount, l10n.localeName);
    final unit = symbol?.value.trim() ?? '';
    final overflow = maxLines == null ? null : TextOverflow.ellipsis;
    if (unit.isEmpty) {
      return Text(formatted, maxLines: maxLines, overflow: overflow);
    }

    // Keep the separator and the symbol position from the localized message.
    const symbolSlot = '{symbol}';
    final label = l10n.tokenAmountWithSymbol(formatted, symbolSlot);
    final [before, after] = label.split(symbolSlot);
    return Text.rich(
      TextSpan(
        text: before,
        children: [
          TextSpan(text: unit, style: symbolStyle),
          if (after.isNotEmpty) TextSpan(text: after),
        ],
      ),
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
