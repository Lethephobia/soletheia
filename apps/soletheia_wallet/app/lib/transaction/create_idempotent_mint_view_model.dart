import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../token/mint_account.dart';
import '../token/mint_display_info.dart';
import 'instruction_mints.dart';

part 'create_idempotent_mint_view_model.g.dart';

@riverpod
AsyncValue<({MintAccount mint, TokenDisplayInfo info})?>
createIdempotentMintViewModel(
  Ref ref,
  MintAccountAddress address,
) {
  final held = ref
      .watch(instructionMintsProvider(includeFrozen: true))
      .value
      ?.where((item) => item.mint.address == address)
      .firstOrNull;
  if (held != null) return AsyncData((mint: held.mint, info: held.info));

  final account = ref.watch(mintAccountProvider(address));
  return account.whenData((snapshot) {
    if (snapshot == null) return null;
    return (
      mint: snapshot.mint,
      info: ref.watch(mintDisplayInfoProvider(address)),
    );
  });
}
