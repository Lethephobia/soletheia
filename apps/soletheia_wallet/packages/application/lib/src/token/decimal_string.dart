String decimalString(BigInt amount, int decimals) {
  final digits = amount.abs().toString().padLeft(decimals + 1, '0');
  final point = digits.length - decimals;
  final fraction = digits.substring(point).replaceFirst(RegExp(r'0+$'), '');
  final whole = '${amount.isNegative ? '-' : ''}${digits.substring(0, point)}';
  return fraction.isEmpty ? whole : '$whole.$fraction';
}
