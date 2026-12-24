import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../transaction/planned_token_accounts.dart';
import '../../transaction/transfer_checked_destination.dart';
import '../nft_detail/nft_detail_view_model.dart';
import '../transaction_creation/transaction_creation_view_model.dart';
import 'nft_send_view_state.dart';

part 'nft_send_view_model.g.dart';

@riverpod
class NftSendViewModel extends _$NftSendViewModel {
  ProviderSubscription<AsyncValue<TransferCheckedDestination?>>? _destination;

  @override
  NftSendViewState? build(String assetId, {int? index}) {
    final draft = ref.watch(transactionCreationViewModelProvider).value;
    if (draft == null) return null;
    final detail = nftDetailViewModelProvider(assetId);
    final transfer = ref.watch(detail.select((value) => value.transfer));
    if (transfer is! NftTransferCheckedResolution ||
        draft.feePayer != transfer.source.owner) {
      return null;
    }
    final source = transfer.source;
    TransferCheckedInstructionDraft? original;
    if (index != null) {
      if (index < 0 || index >= draft.instructions.length) return null;
      final instruction = draft.instructions[index];
      if (instruction is! TransferCheckedInstructionDraft ||
          instruction.source != source.address ||
          instruction.mint != source.mint ||
          instruction.authority != source.owner ||
          instruction.tokenProgram != source.program ||
          instruction.amount != source.amount ||
          instruction.decimals != transfer.decimals) {
        return null;
      }
      original = instruction;
    }

    // Artwork and metadata can arrive after the user starts typing.
    final nft = ref.listen(detail.select((value) => value.nft), (_, next) {
      if (next != null) state = state?.copyWith(nft: next);
    }).read();
    if (nft == null) return null;
    final planned = ref.listen(plannedTokenAccountsProvider(index), (_, next) {
      state = state?.copyWith(planned: next.value ?? const {});
    });
    final form = NftSendViewState(
      nft: nft,
      transfer: transfer,
      original: original,
      destination: original?.destination.value.toBase58() ?? '',
      planned: planned.read().value ?? const {},
    );
    return _watchDestination(form);
  }

  NftSendViewState _watchDestination(NftSendViewState form) {
    _destination?.close();
    _destination = null;
    final input = AccountAddress.tryParse(form.destination.trim());
    if (input == null) return form.copyWith(resolution: null);
    final source = form.transfer.source;
    _destination = ref.listen(
      transferCheckedDestinationProvider(
        index: index,
        input: input,
        source: source.address,
        mint: source.mint,
        tokenProgram: source.program,
      ),
      (_, next) => state = state?.copyWith(resolution: next),
    );
    return form.copyWith(resolution: _destination!.read());
  }

  void editDestination(String value) {
    final form = state;
    if (form == null) return;
    state = _watchDestination(form.copyWith(destination: value));
  }

  bool save() {
    final form = state;
    if (form == null) return false;
    final destination = form.resolution?.asData?.value;
    if (destination is! ResolvedTransferCheckedDestination) {
      state = form.copyWith(submitted: true);
      return false;
    }
    final source = form.transfer.source;
    ref
        .read(transactionCreationViewModelProvider.notifier)
        .saveTransferChecked(
          source: source,
          destination: destination,
          amount: source.amount,
          decimals: form.transfer.decimals,
          nftInfo: form.info,
          index: index,
        );
    return true;
  }
}
