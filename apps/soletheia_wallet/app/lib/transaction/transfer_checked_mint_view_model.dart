import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'instruction_mint.dart';
import 'instruction_mints.dart';

part 'transfer_checked_mint_view_model.g.dart';

@riverpod
InstructionMint? transferCheckedMintViewModel(
  Ref ref,
  MintAccountAddress mint,
) {
  final mints = ref.watch(instructionMintsProvider(includeFrozen: false)).value;
  return mints?.where((item) => item.mint.address == mint).firstOrNull;
}
