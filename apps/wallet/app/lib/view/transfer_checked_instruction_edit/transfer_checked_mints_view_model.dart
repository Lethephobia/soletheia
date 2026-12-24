import 'package:application/nft.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../nft/nft_transfer_resolver.dart';
import '../../transaction/instruction_mint.dart';
import '../../transaction/instruction_mints.dart';
import '../token_list/nft_list_view_model.dart';
import '../transaction_creation/transaction_creation_view_model.dart';
import 'transfer_checked_mint.dart';

part 'transfer_checked_mints_view_model.g.dart';

@riverpod
AsyncValue<List<TransferCheckedMint>> transferCheckedMintsViewModel(
  Ref ref,
  int? index,
) {
  final draft = ref.watch(transactionCreationViewModelProvider).value;
  if (draft == null) return const AsyncData([]);
  final fungible = ref.watch(instructionMintsProvider(includeFrozen: false));
  final assets = ref.watch(nftListViewModelProvider());
  final resolver = ref.watch(nftTransferResolverProvider);
  final reserved = {
    for (final (position, instruction) in draft.instructions.indexed)
      if (position != index && instruction is TransferCheckedInstructionDraft)
        instruction.mint,
  };
  final seen = <MintAccountAddress>{};
  final nfts = <TransferCheckedMint>[];
  for (final nft in assets.value ?? const <Nft>[]) {
    final mint = nft.mintAddress;
    if (mint == null || !seen.add(mint) || reserved.contains(mint)) continue;
    final transfer = resolver.resolve(nft, owner: draft.feePayer);
    if (transfer is! NftTransferCheckedResolution) continue;
    nfts.add((
      address: transfer.source.mint,
      program: transfer.source.program,
      decimals: transfer.decimals,
      accounts: [transfer.source],
      info: TokenDisplayInfo(
        name: nft.name,
        symbol: nft.symbol,
        image: nft.image,
      ),
      nft: nft,
    ));
  }

  // One slow reader must not block transfers from the other group.
  final choices = <TransferCheckedMint>[
    for (final item in fungible.value ?? const <InstructionMint>[])
      if (!seen.contains(item.mint.address))
        (
          address: item.mint.address,
          program: item.mint.program,
          decimals: item.mint.decimals,
          accounts: item.accounts,
          info: item.info,
          nft: null,
        ),
    ...nfts,
  ];
  if (choices.isEmpty && (!fungible.hasValue || !assets.hasValue)) {
    return const AsyncLoading();
  }
  return AsyncData(choices);
}
