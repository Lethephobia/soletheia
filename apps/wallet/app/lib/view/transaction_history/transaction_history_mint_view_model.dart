import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../token/mint_display_info.dart';

part 'transaction_history_mint_view_model.g.dart';

@riverpod
TokenDisplayInfo transactionHistoryMintViewModel(
  Ref ref,
  MintAccountAddress mint,
) {
  return ref.watch(mintDisplayInfoProvider(mint));
}
