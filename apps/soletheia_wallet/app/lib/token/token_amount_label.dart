import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';

class TokenAmountLabel extends StatelessWidget {
  const TokenAmountLabel({
    super.key,
    required this.token,
    required this.info,
    required this.symbolStyle,
  });

  final TokenHolding token;
  final TokenDisplayInfo info;
  final TextStyle? symbolStyle;

  @override
  Widget build(BuildContext context) {
    final amount = token.totalAmount.toDecimalString(
      token.mintAccount.decimals,
    );
    final symbol = info.symbol?.value.trim() ?? '';
    if (symbol.isEmpty) {
      return Text(amount, maxLines: 1, overflow: TextOverflow.ellipsis);
    }

    // Keep the separator and the symbol position from the localized message.
    const symbolSlot = '{symbol}';
    final label = AppLocalizations.of(context)
        .tokenAmountWithSymbol(amount, symbolSlot);
    final [before, after] = label.split(symbolSlot);
    return Text.rich(
      TextSpan(
        text: before,
        children: [
          TextSpan(
            text: symbol,
            style: symbolStyle?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (after.isNotEmpty) TextSpan(text: after),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
