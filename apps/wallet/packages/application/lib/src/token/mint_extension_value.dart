import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../network/unix_timestamp.dart';
import 'ae_ciphertext.dart';
import 'default_token_account_state.dart';
import 'el_gamal_ciphertext.dart';
import 'el_gamal_pubkey.dart';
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

  const factory MintExtensionValue.tokenMetadata(
    TokenName name,
    TokenSymbol symbol,
    TokenMetadataUri? uri, {
    AccountAddress? updateAuthority,
    @Default(TokenAdditionalMetadata.empty())
    TokenAdditionalMetadata additionalMetadata,
  }) = MintExtensionTokenMetadata;

  const factory MintExtensionValue.transferFeeConfig({
    required AccountAddress? transferFeeConfigAuthority,
    required AccountAddress? withdrawWithheldAuthority,
    required TokenAmount withheldAmount,
    required TransferFee olderTransferFee,
    required TransferFee newerTransferFee,
  }) = MintExtensionTransferFeeConfig;

  const factory MintExtensionValue.interestBearingConfig({
    required AccountAddress? rateAuthority,
    required UnixTimestamp initializationTimestamp,
    required InterestRateBasisPoints preUpdateAverageRate,
    required UnixTimestamp lastUpdateTimestamp,
    required InterestRateBasisPoints currentRate,
  }) = MintExtensionInterestBearingConfig;

  const factory MintExtensionValue.defaultAccountState(
    DefaultTokenAccountState state,
  ) = MintExtensionDefaultAccountState;

  const factory MintExtensionValue.confidentialTransferMint({
    required AccountAddress? authority,
    required bool autoApproveNewAccounts,
    required ElGamalPubkey? auditorElgamalPubkey,
  }) = MintExtensionConfidentialTransferMint;

  const factory MintExtensionValue.nonTransferable() =
      MintExtensionNonTransferable;

  const factory MintExtensionValue.confidentialMintBurn({
    required ElGamalCiphertext confidentialSupply,
    required AeCiphertext decryptableSupply,
    required ElGamalPubkey supplyElgamalPubkey,
    required ElGamalCiphertext pendingBurn,
  }) = MintExtensionConfidentialMintBurn;

  const factory MintExtensionValue.confidentialTransferFeeConfig({
    required AccountAddress? authority,
    required ElGamalPubkey withdrawWithheldAuthorityElgamalPubkey,
    required bool harvestToMintEnabled,
    required ElGamalCiphertext withheldAmount,
  }) = MintExtensionConfidentialTransferFeeConfig;

  const factory MintExtensionValue.pausable({
    AccountAddress? authority,
    required bool paused,
  }) = MintExtensionPausable;

  const factory MintExtensionValue.tokenGroup(TokenGroup tokenGroup) =
      MintExtensionTokenGroup;

  const factory MintExtensionValue.tokenGroupMember(
    AccountAddress group,
    TokenGroupMemberNumber memberNumber,
  ) = MintExtensionTokenGroupMember;

  const factory MintExtensionValue.scaledUiAmount(
    ScaledUiAmountMultiplier multiplier,
    ScaledUiAmountMultiplier newMultiplier,
    UnixTimestamp newMultiplierEffectiveTimestamp, {
    AccountAddress? authority,
  }) = MintExtensionScaledUiAmount;
}
