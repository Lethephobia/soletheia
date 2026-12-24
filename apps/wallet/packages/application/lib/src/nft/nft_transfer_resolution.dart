import 'package:freezed_annotation/freezed_annotation.dart';

import '../token/token_account.dart';
import '../token/token_decimals.dart';
import 'nft_transfer_unavailable_reason.dart';

part 'nft_transfer_resolution.freezed.dart';

@Freezed(copyWith: false)
sealed class NftTransferResolution with _$NftTransferResolution {
  const NftTransferResolution._();

  /// The exact token account holding the single unit for TransferChecked.
  const factory NftTransferResolution.resolved({
    required TokenAccount source,
    required TokenDecimals decimals,
  }) = ResolvedNftTransfer;

  const factory NftTransferResolution.unavailable(
    NftTransferUnavailableReason reason,
  ) = UnavailableNftTransfer;

  bool get canSend => this is ResolvedNftTransfer;
}
