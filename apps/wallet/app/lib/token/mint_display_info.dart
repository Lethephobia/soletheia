import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../nft/nft_account_display_info.dart';
import 'mint_account.dart';
import 'token_display_infos.dart';

part 'mint_display_info.g.dart';

@riverpod
TokenDisplayInfo mintDisplayInfo(
  Ref ref,
  MintAccountAddress address, {
  MintAccount? fallback,
}) {
  final result = ref.watch(mintAccountProvider(address));
  final snapshot = result.isReloading ? null : result.value;
  final mint = snapshot?.mint ?? fallback;
  if (mint == null) return const TokenDisplayInfo();
  final extension = mint.extensionOf(MintExtensionType.tokenMetadata)?.value;
  final inline = extension is MintExtensionTokenMetadata ? extension : null;
  if (mint.isNonFungible) {
    return ref.watch(
      nftAccountDisplayInfoProvider(
        name: mint.metadata?.name ?? inline?.name,
        symbol: mint.metadata?.symbol ?? inline?.symbol,
        uri: mint.metadata?.uri ?? inline?.uri,
      ),
    );
  }
  final info = snapshot == null
      ? null
      : ref.watch(tokenDisplayInfosProvider(snapshot.query)).value?[address];
  final name = info?.name ?? mint.metadata?.name ?? inline?.name;
  final symbol = info?.symbol ?? mint.metadata?.symbol ?? inline?.symbol;
  return TokenDisplayInfo(
    name: name != null && name.value.trim().isNotEmpty ? name : null,
    symbol: symbol != null && symbol.value.trim().isNotEmpty ? symbol : null,
    image: info?.image,
  );
}
