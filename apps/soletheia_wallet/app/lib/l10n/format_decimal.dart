import 'package:intl/intl.dart';

final _groupBoundary = RegExp(r'(?<=\d)(?=(?:\d{3})+$)');

String formatDecimal(String value, String locale) {
  final separators = NumberFormat.decimalPattern(locale).symbols;
  // Group the exact digits without rounding large values through a double.
  final parts = value.split('.');
  parts.first = parts.first.replaceAll(_groupBoundary, separators.GROUP_SEP);
  return parts.join(separators.DECIMAL_SEP);
}
