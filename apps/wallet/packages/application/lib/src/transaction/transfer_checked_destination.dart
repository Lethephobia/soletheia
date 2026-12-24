import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../token/token_account_address.dart';

part 'transfer_checked_destination.freezed.dart';

@freezed
sealed class TransferCheckedDestination with _$TransferCheckedDestination {
  const factory TransferCheckedDestination.offCurveOwner() =
      OffCurveTransferCheckedOwner;

  const factory TransferCheckedDestination.resolved({
    required TokenAccountAddress address,
    required AccountAddress owner,
    required bool fromOwner,
    @Default(false) bool ownerAccountMissing,
    required bool requiresCreation,
  }) = ResolvedTransferCheckedDestination;
}
