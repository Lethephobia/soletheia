import 'package:application/token.dart';
import 'package:intl/intl.dart';

final _groupBoundary = RegExp(r'(?<=\d)(?=(?:\d{3})+$)');

String formatMintAmount(
  TokenAmount amount,
  TokenDecimals decimals,
  String locale,
) {
  final separators = NumberFormat.decimalPattern(locale).symbols;
  // Group the exact digits without rounding large token amounts through a double.
  final parts = amount.toDecimalString(decimals).split('.');
  parts.first = parts.first.replaceAll(_groupBoundary, separators.GROUP_SEP);
  return parts.join(separators.DECIMAL_SEP);
}
