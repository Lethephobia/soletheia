import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'token_metadata_uri.dart';
import 'token_name.dart';
import 'token_symbol.dart';

part 'mint_extension_value.freezed.dart';

@freezed
sealed class MintExtensionValue with _$MintExtensionValue {
  const factory MintExtensionValue.address(AccountAddress? address) =
      MintExtensionAddress;
  const factory MintExtensionValue.metadata(
    TokenName name,
    TokenSymbol symbol,
    TokenMetadataUri? uri,
  ) = MintExtensionMetadata;
  const factory MintExtensionValue.transferFee(BigInt epoch, int basisPoints) =
      MintExtensionTransferFee;
  const factory MintExtensionValue.interestRate(int basisPoints) =
      MintExtensionInterestRate;
  const factory MintExtensionValue.defaultState({required bool frozen}) =
      MintExtensionDefaultState;
  const factory MintExtensionValue.autoApproval({required bool enabled}) =
      MintExtensionAutoApproval;
  const factory MintExtensionValue.harvestToMint({required bool enabled}) =
      MintExtensionHarvestToMint;
  const factory MintExtensionValue.pausable({required bool paused}) =
      MintExtensionPausable;
  const factory MintExtensionValue.group(BigInt size, BigInt maxSize) =
      MintExtensionGroup;
  const factory MintExtensionValue.groupMember(
    AccountAddress group,
    BigInt number,
  ) = MintExtensionGroupMember;
  const factory MintExtensionValue.scale(
    double multiplier,
    double nextMultiplier,
    int effectiveTimestamp,
  ) = MintExtensionScale;
}
