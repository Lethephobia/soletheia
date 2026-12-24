import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../token/token_offchain_metadata.dart';

part 'nft_account_display_info.g.dart';

/// Resolves an NFT from its on-chain fields without assuming wallet ownership.
@riverpod
TokenDisplayInfo nftAccountDisplayInfo(
  Ref ref, {
  required TokenName? name,
  required TokenMetadataUri? uri,
  TokenSymbol? symbol,
}) {
  final metadata = uri == null
      ? null
      : ref.watch(tokenOffchainMetadataProvider(uri)).asData?.value;
  final title = name != null && name.value.trim().isNotEmpty
      ? name
      : metadata?.name;
  final ticker = symbol != null && symbol.value.trim().isNotEmpty
      ? symbol
      : metadata?.symbol;
  return TokenDisplayInfo(
    name: title != null && title.value.trim().isNotEmpty
        ? TokenName(title.value.trim())
        : null,
    symbol: ticker != null && ticker.value.trim().isNotEmpty
        ? TokenSymbol(ticker.value.trim())
        : null,
    image: metadata?.image,
  );
}
