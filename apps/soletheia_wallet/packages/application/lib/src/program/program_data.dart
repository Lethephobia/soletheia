import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';

part 'program_data.freezed.dart';

@freezed
sealed class ProgramData with _$ProgramData {
  const factory ProgramData({
    required AccountAddress programdataAddress,
    required int slot,
    AccountAddress? upgradeAuthorityAddress,
  }) = _ProgramData;
}
