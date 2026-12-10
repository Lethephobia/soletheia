import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'mint_account.dart';
import 'token_display_infos.dart';

part 'mint_display_info.g.dart';

@riverpod
TokenDisplayInfo mintDisplayInfo(Ref ref, MintAccount fallback) {
  final result = ref.watch(mintAccountProvider(fallback.address));
  final snapshot = result.isReloading ? null : result.value;
  final mint = snapshot?.mint ?? fallback;
  final info = snapshot == null
      ? null
      : ref
            .watch(tokenDisplayInfosProvider(snapshot.query))
            .value?[mint.address];
  final extension = mint.extensionOf(MintExtensionType.tokenMetadata)?.value;
  final inline = extension is MintExtensionTokenMetadata ? extension : null;
  final name = info?.name ?? mint.metadata?.name ?? inline?.name;
  final symbol = info?.symbol ?? mint.metadata?.symbol ?? inline?.symbol;
  return TokenDisplayInfo(
    name: name != null && name.value.trim().isNotEmpty ? name : null,
    symbol: symbol != null && symbol.value.trim().isNotEmpty ? symbol : null,
    image: info?.image,
  );
}
