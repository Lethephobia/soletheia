import 'package:freezed_annotation/freezed_annotation.dart';

import '../token/lamports.dart';
import 'compute_units.dart';
import 'transaction_byte_size.dart';

part 'transaction_config.freezed.dart';

/// Inline resource requests of a v1 message. Null means the field was unset.
@Freezed(copyWith: false)
sealed class TransactionConfig with _$TransactionConfig {
  const factory TransactionConfig({
    ComputeUnits? computeUnitLimit,
    TransactionByteSize? heapSize,
    TransactionByteSize? loadedAccountsDataSizeLimit,
    Lamports? priorityFee,
  }) = _TransactionConfig;
}
