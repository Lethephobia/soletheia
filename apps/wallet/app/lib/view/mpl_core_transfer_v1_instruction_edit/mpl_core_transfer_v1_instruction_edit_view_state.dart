import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'mpl_core_transfer_v1_instruction_edit_view_state.freezed.dart';

@freezed
abstract class MplCoreTransferV1InstructionEditViewState
    with _$MplCoreTransferV1InstructionEditViewState {
  const MplCoreTransferV1InstructionEditViewState._();

  const factory MplCoreTransferV1InstructionEditViewState({
    required AccountAddress payer,
    required AsyncValue<
      Map<NftAssetId, ({Nft nft, NftTransferV1Resolution transfer})>
    >
    assets,
    NftAssetId? initialAsset,
    NftAssetId? asset,
    @Default('') String initialNewOwner,
    @Default('') String newOwner,
    AsyncValue<Account?>? ownerAccount,
    @Default(false) bool submitted,
  }) = _MplCoreTransferV1InstructionEditViewState;

  bool get hasChanges => asset != initialAsset || newOwner != initialNewOwner;

  NftTransferV1Resolution? get transfer => assets.value?[asset]?.transfer;

  AccountAddress? get validatedOwner {
    final input = AccountAddress.tryParse(newOwner.trim());
    if (input == null ||
        input == transfer?.authority ||
        input == asset?.value ||
        input == transfer?.collection) {
      return null;
    }
    return switch (ownerAccount) {
      AsyncData(value: null) => input,
      AsyncData(value: final SystemAccountVariant account)
          when account.data.space == 0 && account.address == input =>
        input,
      _ => null,
    };
  }

  bool get checkingOwner =>
      ownerAccount is AsyncLoading || ownerAccount is AsyncError;
}
