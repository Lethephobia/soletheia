import 'package:freezed_annotation/freezed_annotation.dart';

import 'lamports_exception.dart';
import 'sol.dart';

part 'lamports.freezed.dart';

@Freezed(copyWith: false)
sealed class Lamports with _$Lamports {
  factory Lamports(BigInt value) = _Lamports;

  Lamports._(this.value) {
    if (value.isNegative) throw NegativeLamports(value);
  }

  final BigInt value;

  Sol toSol() => Sol(this);
}
