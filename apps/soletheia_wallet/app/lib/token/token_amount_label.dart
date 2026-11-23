import 'package:application/token.dart';

import '../l10n.dart';

String tokenAmountLabel(
  AppLocalizations l10n,
  TokenHolding token,
  TokenDisplayInfo info,
) {
  final amount = token.totalAmount.toDecimalString(token.mintAccount.decimals);
  final symbol = info.symbol?.value.trim() ?? '';
  return symbol.isEmpty ? amount : l10n.tokenAmountWithSymbol(amount, symbol);
}
