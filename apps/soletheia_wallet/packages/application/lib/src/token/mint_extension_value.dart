import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../network/epoch.dart';
import 'token_additional_metadata.dart';
import 'token_metadata_uri.dart';
import 'token_name.dart';
import 'token_symbol.dart';
import 'transfer_fee_basis_points.dart';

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

  const factory MintExtensionValue.transferFee(
    Epoch epoch,
    TransferFeeBasisPoints transferFeeBasisPoints,
  ) = MintExtensionTransferFee;

  const factory MintExtensionValue.interestRate(int currentRate) =
      MintExtensionInterestRate;

  const factory MintExtensionValue.defaultState({required bool frozen}) =
      MintExtensionDefaultState;

  const factory MintExtensionValue.autoApproval({
    required bool autoApproveNewAccounts,
  }) = MintExtensionAutoApproval;

  const factory MintExtensionValue.harvestToMint({
    required bool harvestToMintEnabled,
  }) = MintExtensionHarvestToMint;

  const factory MintExtensionValue.pausable({required bool paused}) =
      MintExtensionPausable;

  const factory MintExtensionValue.group(BigInt size, BigInt maxSize) =
      MintExtensionGroup;

  const factory MintExtensionValue.groupMember(
    AccountAddress group,
    BigInt memberNumber,
  ) = MintExtensionGroupMember;

  const factory MintExtensionValue.scale(
    double multiplier,
    double newMultiplier,
    int newMultiplierEffectiveTimestamp,
  ) = MintExtensionScale;
}
