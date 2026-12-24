final _decimalPattern = RegExp(r'^(?:[0-9]+(?:\.[0-9]*)?|\.[0-9]+)$');

/// Converts a decimal amount to unsigned 64-bit base units without rounding.
BigInt? parseDecimalAmount(String value, int decimals) {
  if (!_decimalPattern.hasMatch(value)) return null;
  final parts = value.split('.');
  final fraction = parts.length == 2 ? parts.last : '';
  if (fraction.length > decimals) return null;
  final digits = parts.first + fraction.padRight(decimals, '0');
  final units = BigInt.parse(digits, radix: 10);
  return units.bitLength <= 64 ? units : null;
}
