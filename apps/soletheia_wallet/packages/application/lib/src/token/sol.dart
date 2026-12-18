import 'package:freezed_annotation/freezed_annotation.dart';

import 'decimal_string.dart';
import 'lamports.dart';

part 'sol.freezed.dart';

@Freezed(copyWith: false)
sealed class Sol with _$Sol {
  const factory Sol(Lamports lamports) = _Sol;

  const Sol._();
  static const _decimals = 9;
  static final _decimalPattern = RegExp(r'^(?:[0-9]+(?:\.[0-9]*)?|\.[0-9]+)$');

  /// Parses decimal SOL without rounding fractions of a lamport.
  static Sol? tryParse(String value) {
    if (!_decimalPattern.hasMatch(value)) return null;
    final parts = value.split('.');
    final fraction = parts.length == 2 ? parts.last : '';
    if (fraction.length > _decimals) return null;
    final digits = parts.first + fraction.padRight(_decimals, '0');
    final lamports = BigInt.parse(digits, radix: 10);
    if (lamports.bitLength > 64) return null;
    return Sol(Lamports(lamports));
  }

  String toDecimalString() => decimalString(lamports.value, _decimals);
}
