import 'package:freezed_annotation/freezed_annotation.dart';

import 'epoch_exception.dart';

part 'epoch.freezed.dart';

/// A Solana epoch number.
@Freezed(copyWith: false)
sealed class Epoch with _$Epoch {
  factory Epoch(BigInt value) = _Epoch;

  Epoch._(this.value) {
    if (value.isNegative || value.bitLength > 64) {
      throw EpochOutOfRange(value);
    }
  }

  final BigInt value;
}
