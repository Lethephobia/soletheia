import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../token/token_account.dart';
import '../token/token_decimals.dart';
import 'nft_asset_id.dart';
import 'nft_transfer_unavailable_reason.dart';

part 'nft_transfer_resolution.freezed.dart';

@Freezed(copyWith: false)
sealed class NftTransferResolution with _$NftTransferResolution {
  const NftTransferResolution._();

  /// The exact token account holding the single unit for TransferChecked.
  const factory NftTransferResolution.transferChecked({
    required TokenAccount source,
    required TokenDecimals decimals,
  }) = NftTransferCheckedResolution;

  /// The Core asset changes owners directly, without an SPL token account.
  const factory NftTransferResolution.transferV1({
    required NftAssetId asset,
    AccountAddress? collection,
    required AccountAddress authority,
  }) = NftTransferV1Resolution;

  const factory NftTransferResolution.unavailable(
    NftTransferUnavailableReason reason,
  ) = UnavailableNftTransfer;

  bool get canSend => this is! UnavailableNftTransfer;
}
