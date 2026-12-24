import 'package:freezed_annotation/freezed_annotation.dart';

import '../token/lamports.dart';
import 'compute_unit_limit.dart';
import 'loaded_accounts_data_size_limit.dart';
import 'transaction_byte_size.dart';

part 'transaction_config_draft.freezed.dart';

/// The user's v1 message settings before simulation resolves automatic limits.
@freezed
sealed class TransactionConfigDraft with _$TransactionConfigDraft {
  const factory TransactionConfigDraft({
    @Default(ComputeUnitLimit.auto()) ComputeUnitLimit computeUnitLimit,
    TransactionByteSize? heapSize,
    @Default(LoadedAccountsDataSizeLimit.auto())
    LoadedAccountsDataSizeLimit loadedAccountsDataSizeLimit,
    Lamports? priorityFee,
  }) = _TransactionConfigDraft;
}
