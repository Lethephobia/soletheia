import 'package:freezed_annotation/freezed_annotation.dart';

import 'decimal_string.dart';
import 'lamports.dart';
import 'parse_decimal_amount.dart';

part 'sol.freezed.dart';

@Freezed(copyWith: false)
sealed class Sol with _$Sol {
  const factory Sol(Lamports lamports) = _Sol;

  const Sol._();
  static const _decimals = 9;

  /// Parses decimal SOL without rounding fractions of a lamport.
  static Sol? tryParse(String value) {
    final lamports = parseDecimalAmount(value, _decimals);
    return lamports == null ? null : Sol(Lamports(lamports));
  }

  String toDecimalString() => decimalString(lamports.value, _decimals);
}
