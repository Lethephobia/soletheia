import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../view/transaction_creation/draft_nfts_view_model.dart';
import 'instruction_mints.dart';

part 'transfer_checked_mint_view_model.g.dart';

@riverpod
({List<TokenAccount> accounts, TokenDisplayInfo info})?
transferCheckedMintViewModel(
  Ref ref,
  MintAccountAddress mint,
) {
  final nft = ref.watch(
    draftNftsViewModelProvider.select((nfts) => nfts[mint]),
  );
  if (nft != null) return (accounts: [nft.source], info: nft.info);
  final mints = ref.watch(instructionMintsProvider(includeFrozen: false)).value;
  final held = mints?.where((item) => item.mint.address == mint).firstOrNull;
  return held == null ? null : (accounts: held.accounts, info: held.info);
}
