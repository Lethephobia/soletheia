import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../responsive.dart';

class TokenAmountLabel extends StatelessWidget {
  const TokenAmountLabel({
    super.key,
    required this.amount,
    required this.symbol,
    required this.symbolStyle,
    this.maxLines,
    this.selectable = false,
  });

  final String amount;
  final TokenSymbol? symbol;
  final TextStyle? symbolStyle;
  final int? maxLines;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final formatted = formatDecimal(amount, l10n.localeName);
    final unit = symbol?.value.trim() ?? '';
    final overflow = maxLines == null ? null : TextOverflow.ellipsis;
    if (unit.isEmpty) {
      final text = Text(formatted, maxLines: maxLines, overflow: overflow);
      return selectable ? DetailSelectionArea(child: text) : text;
    }

    if (selectable) {
      return DetailValueText.parts(
        l10n.tokenAmountWithSymbol(formatted, unit),
        values: [formatted],
        unitStyle: symbolStyle,
        maxLines: maxLines,
      );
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
