import 'package:freezed_annotation/freezed_annotation.dart';

import 'decimal_string.dart';
import 'lamports.dart';

part 'sol.freezed.dart';

@Freezed(copyWith: false)
sealed class Sol with _$Sol {
  const factory Sol(Lamports lamports) = _Sol;

  const Sol._();
  static const _decimals = 9;

  String toDecimalString() => decimalString(lamports.value, _decimals);
}
