import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../transaction/instruction_mints.dart';

part 'transfer_checked_symbol_view_model.g.dart';

@riverpod
TokenSymbol? transferCheckedSymbolViewModel(Ref ref, MintAccountAddress mint) {
  final mints = ref.watch(instructionMintsProvider(includeFrozen: false)).value;
  return mints
      ?.where((item) => item.mint.address == mint)
      .firstOrNull
      ?.info
      .symbol;
}
