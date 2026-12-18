import 'package:freezed_annotation/freezed_annotation.dart';

import 'transaction_byte_size.dart';

part 'loaded_accounts_data_size_limit.freezed.dart';

@Freezed(copyWith: false)
sealed class LoadedAccountsDataSizeLimit with _$LoadedAccountsDataSizeLimit {
  static final maximum = TransactionByteSize(64 * 1024 * 1024);

  const factory LoadedAccountsDataSizeLimit.auto() =
      AutoLoadedAccountsDataSizeLimit;

  const factory LoadedAccountsDataSizeLimit.fixed(TransactionByteSize value) =
      FixedLoadedAccountsDataSizeLimit;
}
