import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account/account.dart';
import '../../account/account_address_curve_checker.dart';
import '../../nft/nft_transfer_resolver.dart';
import '../token_list/nft_list_view_model.dart';
import '../transaction_creation/draft_core_nfts_view_model.dart';
import '../transaction_creation/transaction_creation_view_model.dart';
import 'mpl_core_transfer_v1_instruction_edit_view_state.dart';

part 'mpl_core_transfer_v1_instruction_edit_view_model.g.dart';

@riverpod
class MplCoreTransferV1InstructionEditViewModel
    extends _$MplCoreTransferV1InstructionEditViewModel {
  ProviderSubscription<AsyncValue<Account?>>? _ownerAccount;

  @override
  MplCoreTransferV1InstructionEditViewState? build(
    int? index, {
    NftAssetId? initialAsset,
  }) {
    final draft = ref.watch(transactionCreationViewModelProvider).value;
    if (draft == null) return null;
    MplCoreTransferV1InstructionDraft? original;
    if (index != null) {
      if (index < 0 || index >= draft.instructions.length) return null;
      final instruction = draft.instructions[index];
      if (instruction is! MplCoreTransferV1InstructionDraft ||
          instruction.payer != draft.feePayer ||
          instruction.authority != draft.feePayer) {
        return null;
      }
      original = instruction;
    }

    final reserved = {
      for (final (position, instruction) in draft.instructions.indexed)
        if (position != index &&
            instruction is MplCoreTransferV1InstructionDraft)
          instruction.asset,
    };
    final resolver = ref.watch(nftTransferResolverProvider);
    final assets = ref.listen(
      nftListViewModelProvider().select((snapshot) {
        return snapshot.whenData((nfts) {
          return {
            for (final nft in nfts)
              if (nft.standard is CoreNftStandard && !reserved.contains(nft.id))
                if (resolver.resolve(nft, owner: draft.feePayer)
                    case final NftTransferV1Resolution transfer)
                  nft.id: (nft: nft, transfer: transfer),
          };
        });
      }),
      (_, next) => state = state?.copyWith(assets: next),
    );
    final asset = original?.asset ?? initialAsset;
    final newOwner = original?.newOwner.toBase58() ?? '';
    return _watchOwner(
      MplCoreTransferV1InstructionEditViewState(
        payer: draft.feePayer,
        assets: assets.read(),
        initialAsset: asset,
        asset: asset,
        initialNewOwner: newOwner,
        newOwner: newOwner,
      ),
    );
  }

  void selectAsset(NftAssetId? asset) {
    state = state?.copyWith(asset: asset);
  }

  void editNewOwner(String value) {
    final form = state;
    if (form == null) return;
    state = _watchOwner(form.copyWith(newOwner: value));
  }

  MplCoreTransferV1InstructionEditViewState _watchOwner(
    MplCoreTransferV1InstructionEditViewState form,
  ) {
    _ownerAccount?.close();
    _ownerAccount = null;
    final address = AccountAddress.tryParse(form.newOwner.trim());
    if (address == null ||
        address == form.payer ||
        address == SystemAccount.programId ||
        !ref.read(accountAddressCurveCheckerProvider).isOnCurve(address)) {
      return form.copyWith(ownerAccount: null);
    }
    _ownerAccount = ref.listen(
      accountProvider(address.toBase58()),
      (_, next) => state = state?.copyWith(ownerAccount: next),
    );
    return form.copyWith(ownerAccount: _ownerAccount!.read());
  }

  bool save() {
    final form = state;
    final selected = form?.assets.value?[form.asset];
    if (form == null || selected == null) return false;
    final newOwner = form.validatedOwner;
    if (newOwner == null) {
      state = form.copyWith(submitted: true);
      return false;
    }
    final (:nft, :transfer) = selected;
    ref.read(draftCoreNftsViewModelProvider.notifier).record(nft);
    ref
        .read(transactionCreationViewModelProvider.notifier)
        .save(
          InstructionDraft.mplCoreTransferV1(
            asset: transfer.asset,
            collection: transfer.collection,
            payer: form.payer,
            authority: transfer.authority,
            newOwner: newOwner,
          ),
          index: index,
        );
    return true;
  }
}
