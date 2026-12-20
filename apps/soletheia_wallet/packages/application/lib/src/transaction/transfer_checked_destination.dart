import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../token/token_account_address.dart';

part 'transfer_checked_destination.freezed.dart';

@freezed
sealed class TransferCheckedDestination with _$TransferCheckedDestination {
  /// An absent address could be an owner, a missing token account or a typo.
  const factory TransferCheckedDestination.unconfirmedOwner(
    AccountAddress address,
  ) = UnconfirmedTransferCheckedOwner;

  const factory TransferCheckedDestination.resolved({
    required TokenAccountAddress address,
    required AccountAddress owner,
    required bool fromOwner,
    required bool requiresCreation,
  }) = ResolvedTransferCheckedDestination;
}
