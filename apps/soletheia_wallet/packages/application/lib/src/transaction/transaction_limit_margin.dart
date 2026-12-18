import 'package:freezed_annotation/freezed_annotation.dart';

import 'transaction_limit_margin_exception.dart';

part 'transaction_limit_margin.freezed.dart';

/// Extra capacity above a simulation measurement, in whole percent.
@Freezed(copyWith: false)
sealed class TransactionLimitMargin with _$TransactionLimitMargin {
  factory TransactionLimitMargin(int percent) = _TransactionLimitMargin;

  TransactionLimitMargin._(this.percent) {
    if (percent < 0) throw NegativeTransactionLimitMargin(percent);
  }

  final int percent;

  /// Rounds up to a whole unit and bounds the result to a valid v1 limit.
  BigInt limitFor(BigInt measurement, {required BigInt maximum}) {
    final hundred = BigInt.from(100);
    final extra = measurement * BigInt.from(percent);
    final limit = measurement + (extra + hundred - BigInt.one) ~/ hundred;
    if (limit < BigInt.one) return BigInt.one;
    return limit > maximum ? maximum : limit;
  }
}
