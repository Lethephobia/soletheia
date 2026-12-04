import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../network/unix_timestamp.dart';
import 'default_token_account_state.dart';
import 'interest_rate_basis_points.dart';
import 'scaled_ui_amount_multiplier.dart';
import 'token_additional_metadata.dart';
import 'token_amount.dart';
import 'token_group.dart';
import 'token_group_member_number.dart';
import 'token_metadata_uri.dart';
import 'token_name.dart';
import 'token_symbol.dart';
import 'transfer_fee.dart';

part 'mint_extension_value.freezed.dart';

@freezed
sealed class MintExtensionValue with _$MintExtensionValue {
  const factory MintExtensionValue.metadataPointer({
    AccountAddress? authority,
    required AccountAddress? metadataAddress,
  }) = MintExtensionMetadataPointer;

  const factory MintExtensionValue.groupPointer({
    AccountAddress? authority,
    required AccountAddress? groupAddress,
  }) = MintExtensionGroupPointer;

  const factory MintExtensionValue.groupMemberPointer({
    AccountAddress? authority,
    required AccountAddress? memberAddress,
  }) = MintExtensionGroupMemberPointer;

  const factory MintExtensionValue.transferHook({
    AccountAddress? authority,
    required AccountAddress? programId,
  }) = MintExtensionTransferHook;

  const factory MintExtensionValue.permanentDelegate(AccountAddress? delegate) =
      MintExtensionPermanentDelegate;

  const factory MintExtensionValue.mintCloseAuthority(
    AccountAddress? closeAuthority,
  ) = MintExtensionMintCloseAuthority;

  const factory MintExtensionValue.permissionedBurn(AccountAddress? authority) =
      MintExtensionPermissionedBurn;

  const factory MintExtensionValue.metadata(
    TokenName name,
    TokenSymbol symbol,
    TokenMetadataUri? uri, {
    AccountAddress? updateAuthority,
    @Default(TokenAdditionalMetadata.empty())
    TokenAdditionalMetadata additionalMetadata,
  }) = MintExtensionMetadata;

  const factory MintExtensionValue.transferFeeConfig({
    required AccountAddress? transferFeeConfigAuthority,
    required AccountAddress? withdrawWithheldAuthority,
    required TokenAmount withheldAmount,
    required TransferFee olderTransferFee,
    required TransferFee newerTransferFee,
  }) = MintExtensionTransferFeeConfig;

  const factory MintExtensionValue.interestRate(
    InterestRateBasisPoints currentRate,
  ) = MintExtensionInterestRate;

  const factory MintExtensionValue.defaultState(
    DefaultTokenAccountState state,
  ) = MintExtensionDefaultState;

  const factory MintExtensionValue.autoApproval({
    required bool autoApproveNewAccounts,
  }) = MintExtensionAutoApproval;

  const factory MintExtensionValue.harvestToMint({
    required bool harvestToMintEnabled,
  }) = MintExtensionHarvestToMint;

  const factory MintExtensionValue.pausable({required bool paused}) =
      MintExtensionPausable;

  const factory MintExtensionValue.group(TokenGroup value) = MintExtensionGroup;

  const factory MintExtensionValue.groupMember(
    AccountAddress group,
    TokenGroupMemberNumber memberNumber,
  ) = MintExtensionGroupMember;

  const factory MintExtensionValue.scale(
    ScaledUiAmountMultiplier multiplier,
    ScaledUiAmountMultiplier newMultiplier,
    UnixTimestamp newMultiplierEffectiveTimestamp,
  ) = MintExtensionScale;
}
